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
  global.Logger = { log() {} };
  CodeGS.setupSheets();

  // 1) DRY_RUN path must select MockTelephonyAdapter and remain enabled.
  assert.strictEqual(CodeGS.DRY_RUN, true);
  const source = fs.readFileSync(path.join(__dirname, '..', 'google-apps-script', 'Code.js'), 'utf8');
  assert.ok(source.includes('if (DRY_RUN === true)'));
  assert.ok(source.includes('new MockTelephonyAdapter()'));
  assert.ok(source.includes('new DograhTelephonyAdapter({'));

  const customerSheet = global.SpreadsheetApp.getSheetByName('CUSTOMERS');
  customerSheet.appendRow(['C-1', 'Test', '9999988888', 'YES', 'YES', 'VALID', '']);
  CodeGS.createCampaign('PROVIDER-DRY-RUN', 'Provider Test', 'Hello');
  CodeGS.approveCampaign('PROVIDER-DRY-RUN');
  const dryRunResult = await CodeGS.runCampaignBatch('PROVIDER-DRY-RUN');
  assert.strictEqual(dryRunResult.provider, 'MOCK');
  assert.strictEqual(dryRunResult.dryRun, true);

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
