const assert = require('assert');
const fs = require('fs');
const path = require('path');
const { MockTelephonyAdapter, DograhTelephonyAdapter, sanitizeProviderError } = require('../google-apps-script/adapters');
const CampaignQueueEngine = require('../google-apps-script/campaign_queue');
const CodeGS = require('../google-apps-script/Code.js');

class MockRange {
  constructor(sheet, row, col) { this.sheet = sheet; this.row = row; this.col = col; }
  setValue(value) { this.sheet.data[this.row - 1][this.col - 1] = value; return this; }
  setFontWeight() { return this; }
  getValues() { return this.sheet.data; }
}
class MockSheet {
  constructor(name) { this.name = name; this.data = []; }
  clear() { this.data = []; }
  appendRow(row) { this.data.push([...row]); }
  deleteRow(row) { this.data.splice(row - 1, 1); }
  getDataRange() { return new MockRange(this, 1, 1); }
  getRange(row, col) { return new MockRange(this, row, col); }
}
class MockSpreadsheet {
  constructor() { this.sheets = {}; }
  openById() { return this; }
  getActiveSpreadsheet() { return this; }
  insertSheet(name) { this.sheets[name] = new MockSheet(name); return this.sheets[name]; }
  getSheetByName(name) { return this.sheets[name]; }
}

async function main() {
  global.SpreadsheetApp = new MockSpreadsheet();
global.Session = { getScriptTimeZone: () => 'Asia/Kolkata' };
global.Utilities = { formatDate: (date) => '12:00', sleep: () => {} };
global.Session = { getScriptTimeZone: () => 'Asia/Kolkata' };
global.Utilities = { formatDate: (date) => '12:00', sleep: () => {} };
  global.Logger = { log() {} };
  CodeGS.setupSheets();
global.SpreadsheetApp.getSheetByName('SETTINGS').appendRow(['start_time', '00:00']);
global.SpreadsheetApp.getSheetByName('SETTINGS').appendRow(['end_time', '23:59']);
    global.SpreadsheetApp.getSheetByName('SETTINGS').appendRow(['start_time', '00:00']);
    global.SpreadsheetApp.getSheetByName('SETTINGS').appendRow(['end_time', '23:59']);

  // 1) DRY_RUN path must select MockTelephonyAdapter and remain enabled.
  assert.strictEqual(CodeGS.DRY_RUN, true);
  const source = fs.readFileSync(path.join(__dirname, '..', 'google-apps-script', 'Code.js'), 'utf8');
  assert.ok(source.includes('if (DRY_RUN === true)'));
  assert.ok(source.includes('new MockTelephonyAdapter()'));
  assert.ok(source.includes('new DograhTelephonyAdapter({'));

  const customerSheet = global.SpreadsheetApp.getSheetByName('CUSTOMERS');
  customerSheet.appendRow(['C-1', 'Test', '9999988888', 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', 'VALID', '']);
  CodeGS.createCampaign('PROVIDER-DRY-RUN', 'Provider Test', 'Hello');
  CodeGS.approveCampaign('PROVIDER-DRY-RUN');
  const dryRunResult = await CodeGS.runCampaignBatch('PROVIDER-DRY-RUN');
  assert.strictEqual(dryRunResult.status, 'INITIATED');
  

  // 2) Dograh adapter is configuration-driven; no endpoint/key is baked in.
  const dograh = new DograhTelephonyAdapter({ apiEndpoint: 'https://dograh.invalid', apiKey: 'TEST_SECRET_ONLY', workflowId: 1 });
  assert.ok(dograh instanceof DograhTelephonyAdapter);
  assert.strictEqual(dograh.apiEndpoint, 'https://dograh.invalid');
  assert.strictEqual(dograh.workflowId, 1);

  // 3) Provider failure must become FAILED and not escape the batch.
  const failingAdapter = {
    async initiateCall() { throw new Error('simulated Dograh provider failure'); },
    async getCallResult() { throw new Error('must not execute'); }
  };
  const customers = [{
    phone: '+919999988888', customer_name: 'Failure Test', greeting: 'Hi',
    status: 'PENDING', attempts: 0
  }];
  const engine = new CampaignQueueEngine(failingAdapter, { maxAttempts: 3, batchSize: 1, gapBetweenCallsMs: 0 });
  const result = await engine.processBatch(customers, 'APPROVED');
  assert.strictEqual(result.processedCount, 1);
  assert.strictEqual(customers[0].status, 'FAILED');
  assert.strictEqual(customers[0].attempts, 1);
  assert.match(customers[0].error, /simulated Dograh provider failure/);

  // 4) Retry/max-attempt logic remains intact.
  await engine.processBatch(customers, 'APPROVED');
  await engine.processBatch(customers, 'APPROVED');
  assert.strictEqual(customers[0].attempts, 3);
  assert.strictEqual(customers[0].status, 'FAILED');
  const fourth = await engine.processBatch(customers, 'APPROVED');
  assert.strictEqual(fourth.processedCount, 0);
  assert.strictEqual(customers[0].attempts, 3);

  // 5) Secrets are not embedded and provider errors are sanitized.
  assert.ok(!source.includes('TEST_SECRET_ONLY'));
  assert.ok(!source.includes('DOGRAH_API_KEY='));
  assert.ok(!source.includes('X-API-Key: supersecret'));
  const sanitized = sanitizeProviderError('authorization=Bearer supersecret-token api-key=another-secret');
  assert.ok(!sanitized.includes('supersecret-token'));
  assert.ok(!sanitized.includes('another-secret'));

  // 6) Type safety and validation tests for DograhTelephonyAdapter
  let capturedPayload = null;
  const mockFetch = async (url, options) => {
    capturedPayload = JSON.parse(options.body);
    return {
      ok: true,
      json: async () => ({ message: "Call initiated successfully with run name WR-TEL-OUT-12345" })
    };
  };
  global.fetch = mockFetch;

  const testAdapter1 = new DograhTelephonyAdapter({
    apiEndpoint: 'https://dograh.invalid',
    apiKey: 'TEST_KEY',
    workflowId: '1' // string on purpose
  });

  // Numeric phone becomes string, and string workflow_id becomes numeric 1
  capturedPayload = null;
  await testAdapter1.initiateCall(919999911111, {});
  assert.strictEqual(capturedPayload.phone_number, '919999911111');
  assert.strictEqual(capturedPayload.workflow_id, 1);

  // String phone remains unchanged
  capturedPayload = null;
  await testAdapter1.initiateCall('+919999922222', {});
  assert.strictEqual(capturedPayload.phone_number, '+919999922222');

  // Blank/null/undefined phone numbers are rejected before request
  let errorCount = 0;
  try { await testAdapter1.initiateCall('', {}); } catch (e) { errorCount++; }
  try { await testAdapter1.initiateCall(null, {}); } catch (e) { errorCount++; }
  try { await testAdapter1.initiateCall(undefined, {}); } catch (e) { errorCount++; }
  assert.strictEqual(errorCount, 3);

  // 7) Global pacing safety: one call at a time + global daily cap.
  const settingsSheet = global.SpreadsheetApp.getSheetByName('SETTINGS');
  settingsSheet.data = [ ['Key', 'Value'], 
    ['daily_call_limit', '2'],
    ['min_gap_seconds', '60'],
    ['max_gap_seconds', '60'],
    ['start_time', '00:00'],
    ['end_time', '23:59'],
    ['daily_calls', '0'],
    ['daily_call_date', ''],
    ['next_call_after', ''],
    ['active_run_id', ''],
    ['active_campaign_id', ''],
    ['active_customer_id', ''],
    ['active_queue_id', ''],
    ['last_scheduled_campaign_id', '']
  ];

  const customerSheet2 = global.SpreadsheetApp.getSheetByName('CUSTOMERS');
  customerSheet2.clear();
  customerSheet2.appendRow(['customer_id', 'customer_name', 'phone', 'consent_status', 'consent_source', 'consent_timestamp', 'consent_purpose', 'active', 'opt_out_status', 'opt_out_timestamp', 'opt_out_source', 'validation_status', 'error']);
  for (let i = 1; i <= 6; i++) {
    customerSheet2.appendRow([`C-${i}`, `Customer_${i}`, `99999${String(i).padStart(5, '0')}`, 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', 'VALID', '']);
  }

    // Before pacing test, ensure PROVIDER-DRY-RUN is completed
  global.SpreadsheetApp.getSheetByName('CAMPAIGNS').data.forEach(r => { if(r[0] === 'PROVIDER-DRY-RUN') r[3] = 'COMPLETED'; });
  CodeGS.createCampaign('PACE-A', 'Pacing A', 'Hello A');
  CodeGS.createCampaign('PACE-B', 'Pacing B', 'Hello B');
  CodeGS.approveCampaign('PACE-A');
  CodeGS.approveCampaign('PACE-B');

  // First scheduler run starts exactly one call.
  const pace1 = await CodeGS.runScheduledCampaigns(); console.log('pace1', pace1);
  assert.strictEqual(pace1.status, 'INITIATED');
  assert.strictEqual(pace1.processed, 1);

  // Second run reconciles call #1 and starts exactly one call from the other campaign.
  global.SpreadsheetApp.getSheetByName('SETTINGS').data.forEach(r => { if(r[0] === 'next_call_after') r[1] = ''; }); const pace2 = await CodeGS.runScheduledCampaigns(); console.log('pace2', pace2);
  assert.strictEqual(pace2.status, 'INITIATED');
  assert.strictEqual(pace2.processed, 1);

  // Third run reconciles call #2 but global daily cap prevents call #3.
  global.SpreadsheetApp.getSheetByName('SETTINGS').data.forEach(r => { if(r[0] === 'next_call_after') r[1] = ''; }); const pace3 = await CodeGS.runScheduledCampaigns();
  assert.strictEqual(pace3.status, 'DAILY_LIMIT');
  assert.strictEqual(pace3.processed, 0);

  console.log('[PASS] Global daily call cap + single-active-call pacing');

  console.log('[PASS] Mock provider path + DRY_RUN safety');
  console.log('[PASS] Dograh adapter selection/configuration contract');
  console.log('[PASS] Dograh provider failure -> FAILED without batch crash');
  console.log('[PASS] Retry/max-attempt logic preserved');
  console.log('[PASS] No secret leakage');
}

main().catch((error) => {
  console.error('[FAIL] Provider integration tests:', error);
  process.exit(1);
});




