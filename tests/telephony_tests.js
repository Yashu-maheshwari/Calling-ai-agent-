const assert = require('assert');
const MockTelephonyAdapter = require('../integration/telephony/mock_adapter');
const CampaignQueueEngine = require('../google-apps-script/campaign_queue');
const CodeGS = require('../google-apps-script/Code.js');

class MockLock {
  constructor() { this.locked = false; }
  tryLock(timeout) {
    if (this.locked) return false;
    this.locked = true;
    return true;
  }
  releaseLock() { this.locked = false; }
}
class MockLockService {
  constructor() { this.lock = new MockLock(); }
  getScriptLock() { return this.lock; }
}

// Standard test runner shim for zero-dependency execution
if (typeof describe === 'undefined') {
  const tests = [];
  let beforeEachFn = () => {};
  global.beforeEach = (fn) => { beforeEachFn = fn; };
  global.describe = (name, fn) => {
    fn();
    // Run all registered tests sequentially
    (async () => {
      console.log(`\nRunning Test Suite: ${name}`);
      for (const test of tests) {
        try {
          beforeEachFn();
          await test.fn();
          console.log(`  [PASS] ${test.name}`);
        } catch (err) {
          console.error(`  [FAIL] ${test.name}`);
          console.error(err);
          process.exit(1);
        }
      }
    })();
  };
  global.it = (name, fn) => {
    tests.push({ name, fn });
  };
}

// -----------------------------------------------------------------
// Google Sheets Mock API Framework
// -----------------------------------------------------------------
class MockRange {
  constructor(sheet, row, col, numRows = 1, numCols = 1) {
    this.sheet = sheet;
    this.row = row;
    this.col = col;
    this.numRows = numRows;
    this.numCols = numCols;
  }

  setValue(val) {
    this.sheet.data[this.row - 1][this.col - 1] = val;
  }

  setFontWeight(weight) {
    // Mock action, no-op for data preservation
    return this;
  }

  getValues() {
    return this.sheet.data;
  }
}

class MockSheet {
  constructor(name) {
    this.name = name;
    this.data = [];
  }

  clear() {
    this.data = [];
  }

  appendRow(arr) {
    this.data.push([...arr]);
  }

  deleteRow(rowIdx) {
    this.data.splice(rowIdx - 1, 1);
  }

  getDataRange() {
    return new MockRange(this, 1, 1, this.data.length, this.data[0] ? this.data[0].length : 1);
  }

  getRange(row, col) {
    return new MockRange(this, row, col);
  }
}

class MockSpreadsheet {
  constructor() {
    this.sheets = {};
  }

  openById(id) {
    return this;
  }

  insertSheet(name) {
    this.sheets[name] = new MockSheet(name);
    return this.sheets[name];
  }

  getSheetByName(name) {
    return this.sheets[name];
  }

  getActiveSpreadsheet() {
    return this;
  }
}

describe('AME Bazaar Campaign Apps Script & Queue Tests', () => {
  let mockSS;

    beforeEach(() => {
    mockSS = new MockSpreadsheet();
global.mockCallsMap = new Map();
    // Expose mock SpreadsheetApp globally for Code.gs function runs
    global.SpreadsheetApp = mockSS;
    global.Logger = { log: console.log };
    global.LockService = new MockLockService();
global.Session = { getScriptTimeZone: () => 'Asia/Kolkata' };
global.Utilities = { formatDate: () => '2026-10-11', sleep: () => {} };
global.Session = { getScriptTimeZone: () => 'Asia/Kolkata' };
global.Utilities = { formatDate: (date) => date.toISOString().split('T')[0], sleep: () => {} };

    // Setup initial sheet structures
    CodeGS.setupSheets();
mockSS.getSheetByName('SETTINGS').appendRow(['start_time', '00:00']);
mockSS.getSheetByName('SETTINGS').appendRow(['end_time', '23:59']);
  });

  it('should validate and normalize Indian mobile numbers correctly', () => {
    assert.strictEqual(CodeGS.validateIndianMobile('9876543210'), '+919876543210');
    assert.strictEqual(CodeGS.validateIndianMobile('+91 99999 88888'), '+919999988888');
    assert.strictEqual(CodeGS.validateIndianMobile('08888877777'), '+918888877777');
    assert.strictEqual(CodeGS.validateIndianMobile('12345'), null); // too short
    assert.strictEqual(CodeGS.validateIndianMobile('5888877777'), null); // invalid starting digit
  });

  it('should detect V1, V2, and malformed schemas correctly', () => {
    const custSheet = mockSS.getSheetByName('CUSTOMERS');
    
    // V2 is default now in setupSheets
    const schemaV2 = CodeGS.getCustomersSchemaMap(custSheet);
    assert.strictEqual(schemaV2.version, 2);
    assert.strictEqual(schemaV2.map["opt_out_status"], 8);
    
    // Test V1
    custSheet.clear();
    custSheet.appendRow(["customer_id", "customer_name", "phone", "consent_status", "active", "validation_status", "error"]);
    const schemaV1 = CodeGS.getCustomersSchemaMap(custSheet);
    assert.strictEqual(schemaV1.version, 1);
    assert.strictEqual(schemaV1.map["active"], 4);
    assert.strictEqual(schemaV1.map["opt_out_status"], undefined);
    
    // Test Malformed
    custSheet.clear();
    custSheet.appendRow(["customer_id", "phone", "active"]); // Missing required safety fields
    const schemaBad = CodeGS.getCustomersSchemaMap(custSheet);
    assert.strictEqual(schemaBad, null);
    
    // Ensure throwing on validation
    assert.throws(() => { CodeGS.validateCustomers(); }, /Failsafe: Malformed CUSTOMERS schema detected/);
    
    // Reset to V2 for next tests
    custSheet.clear();
    custSheet.appendRow(["customer_id", "customer_name", "phone", "consent_status", "consent_source", "consent_timestamp", "consent_purpose", "active", "opt_out_status", "opt_out_timestamp", "opt_out_source", "validation_status", "error"]);
  });

  it('should completely block V1 schema customers from outbound eligibility', () => {
    const custSheet = mockSS.getSheetByName('CUSTOMERS');
    custSheet.clear();
    custSheet.appendRow(["customer_id", "customer_name", "phone", "consent_status", "active", "validation_status", "error"]);
    custSheet.appendRow(['1', 'Rahul V1', '9999988888', 'YES', 'YES', '', '']);
    custSheet.appendRow(['2', 'No Consent', '8888877777', 'NO', 'YES', '', '']);
    
    CodeGS.validateCustomers();
    
    const data = custSheet.data;
    assert.strictEqual(data[1][5], 'SKIPPED'); // Rahul should be blocked
    assert.strictEqual(data[1][6], 'Outbound blocked: opt-out safety fields unavailable in V1 schema.');
    assert.strictEqual(data[2][5], 'SKIPPED'); // No Consent also blocked
    assert.strictEqual(data[2][6], 'Outbound blocked: opt-out safety fields unavailable in V1 schema.');
    
    // Restore V2 for subsequent tests
    custSheet.clear();
    custSheet.appendRow(["customer_id", "customer_name", "phone", "consent_status", "consent_source", "consent_timestamp", "consent_purpose", "active", "opt_out_status", "opt_out_timestamp", "opt_out_source", "validation_status", "error"]);
  });

  it('should validate and deduplicate customer data rows correctly', () => {
    const custSheet = mockSS.getSheetByName('CUSTOMERS');
    
    // Add raw records
    custSheet.appendRow(['1', 'Rahul', '9999988888', 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', '', '']);
    custSheet.appendRow(['2', 'Duplicate', '99999-88888', 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', '', '']);
    custSheet.appendRow(['3', 'No Consent', '8888877777', 'NO', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', '', '']);
    custSheet.appendRow(['4', 'Inactive', '7777766666', 'YES', 'WEB', '2026', 'Promo', 'NO', 'NO', '', '', '', '']);
    custSheet.appendRow(['5', 'Invalid Phone', '12345', 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', '', '']);
    custSheet.appendRow(['6', 'Opted Out', '6666655555', 'YES', 'WEB', '2026', 'Promo', 'YES', 'YES', '', '', '', '']);

    CodeGS.validateCustomers();
    CodeGS.deduplicateCustomers();

    const data = custSheet.data;
    
    // Check validation states
    assert.strictEqual(data[1][11], 'VALID'); // Rahul
    assert.strictEqual(data[2][11], 'DUPLICATE'); // Duplicate Rahul number
    assert.strictEqual(data[3][11], 'SKIPPED'); // No Consent
    assert.strictEqual(data[4][11], 'SKIPPED'); // Inactive
    assert.strictEqual(data[5][11], 'INVALID'); // Invalid Phone
    assert.strictEqual(data[6][11], 'SKIPPED'); // Opted Out
    assert.strictEqual(data[6][12], 'Customer opted out');
  });

  it('should create campaign queue records from valid customers only', () => {
    const custSheet = mockSS.getSheetByName('CUSTOMERS');
    custSheet.appendRow(['101', 'Rahul', '+919999988888', 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', 'VALID', '']);
    custSheet.appendRow(['102', 'Skip', '+918888877777', 'NO', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', 'SKIPPED', '']);

    CodeGS.createCampaign('CAMP-01', 'Festival 2026', 'Greeting details');

    const campData = mockSS.getSheetByName('CAMPAIGNS').data;
    const queueData = mockSS.getSheetByName('CALL_QUEUE').data;

    assert.strictEqual(campData[1][3], 'DRAFT'); // status
    assert.strictEqual(campData[1][6], 1); // total valid customers

    // Check queue entry
    assert.strictEqual(queueData.length, 2); // Header + 1 record
    assert.strictEqual(queueData[1][1], 'CAMP-01');
    assert.strictEqual(queueData[1][2], '101');
    assert.strictEqual(queueData[1][4], 'PENDING');
  });

  it('should process campaign runs only when status is APPROVED/RUNNING', async () => {
    const custSheet = mockSS.getSheetByName('CUSTOMERS');
    custSheet.appendRow(['101', 'Rahul', '+919999988888', 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', 'VALID', '']);
    CodeGS.createCampaign('CAMP-01', 'Festival 2026', 'Greeting');

    // 1. DRAFT -> blocked
    mockSS.getSheetByName('CAMPAIGNS').data[1][3] = 'DRAFT';
    mockSS.getSheetByName('CALL_QUEUE').data[1][4] = 'PENDING';
    await CodeGS.runCampaignBatch('CAMP-01');
    assert.strictEqual(mockSS.getSheetByName('CALL_QUEUE').data[1][4], 'PENDING');

    mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(['active_run_id', 'next_call_after', 'daily_calls'].includes(r[0])) r[1] = ''; });
    // 2. approved -> accepted
    mockSS.getSheetByName('CAMPAIGNS').data[1][3] = 'approved';
    mockSS.getSheetByName('CALL_QUEUE').data[1][4] = 'PENDING';
    await CodeGS.runCampaignBatch('CAMP-01');
    assert.ok(['COMPLETED', 'FAILED', 'RUNNING'].includes(mockSS.getSheetByName('CALL_QUEUE').data[1][4]));

    mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(['active_run_id', 'next_call_after', 'daily_calls'].includes(r[0])) r[1] = ''; });
    // 3. APPROVED -> accepted
    mockSS.getSheetByName('CAMPAIGNS').data[1][3] = 'APPROVED';
    mockSS.getSheetByName('CALL_QUEUE').data[1][4] = 'PENDING';
    await CodeGS.runCampaignBatch('CAMP-01');
    assert.ok(['COMPLETED', 'FAILED', 'RUNNING'].includes(mockSS.getSheetByName('CALL_QUEUE').data[1][4]));

    mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(['active_run_id', 'next_call_after', 'daily_calls'].includes(r[0])) r[1] = ''; });
    // 4. " APPROVED " -> accepted
    mockSS.getSheetByName('CAMPAIGNS').data[1][3] = ' APPROVED ';
    mockSS.getSheetByName('CALL_QUEUE').data[1][4] = 'PENDING';
    await CodeGS.runCampaignBatch('CAMP-01');
    assert.ok(['COMPLETED', 'FAILED', 'RUNNING'].includes(mockSS.getSheetByName('CALL_QUEUE').data[1][4]));

    mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(['active_run_id', 'next_call_after', 'daily_calls'].includes(r[0])) r[1] = ''; });
    // 5. REJECTED -> blocked
    mockSS.getSheetByName('CAMPAIGNS').data[1][3] = 'REJECTED';
    mockSS.getSheetByName('CALL_QUEUE').data[1][4] = 'PENDING';
    await CodeGS.runCampaignBatch('CAMP-01');
    assert.strictEqual(mockSS.getSheetByName('CALL_QUEUE').data[1][4], 'PENDING');
  });

  it('should successfully complete a full 7,000-customer dry-run simulation', async () => {
    const custSheet = mockSS.getSheetByName('CUSTOMERS');
    
    // 1. Generate 7,000 customers
    for (let i = 1; i <= 7000; i++) {
      custSheet.appendRow([
        `C-${i}`,
        `Customer_${i}`,
        `99999${String(i).padStart(5, '0')}`,
        'YES', 'WEB', '2026', 'Promo',
        'YES', 'NO', '', '',
        '', ''
      ]);
    }

    // 2. Run validations and deduplication
    CodeGS.validateCustomers();
    CodeGS.deduplicateCustomers();

    // 3. Create Campaign
    CodeGS.createCampaign('CAMP-7K', 'Raksha Bandhan 7K', 'Welcome greeting');

    // Verify 7,000 records queued
    const totalCount = mockSS.getSheetByName('CAMPAIGNS').data[1][6];
    assert.strictEqual(totalCount, 7000);

    // 4. Approve Campaign
    CodeGS.approveCampaign('CAMP-7K');

    // Update settings: change batch size to 7,000
    const settingsSheet = mockSS.getSheetByName('SETTINGS');
    settingsSheet.data.forEach(r => { if(r[0] === 'daily_call_limit') r[1] = 10000; });
    
    // Clear state before starting loop
    mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(['active_run_id', 'next_call_after', 'daily_calls'].includes(r[0])) r[1] = ''; });
    
    const origInit = global.MockTelephonyAdapter.prototype.initiateCall;
    global.MockTelephonyAdapter.prototype.initiateCall = async function(phone, context) {
      const runId = 'mock_run_' + Date.now() + '_' + Math.floor(Math.random() * 1000);
      this.calls.set(runId, { phone, context, isCompleted: true, result: 'completed', duration: 30 });
      return runId;
    };
    const start = Date.now();
    let res;
    do {
      mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(r[0] === 'next_call_after') r[1] = ''; }); // Only clear gap timer, KEEP active_run_id so it finalizes!
      res = await CodeGS.runCampaignBatch('CAMP-7K');
    } while (res.status === 'INITIATED' || res.status === 'WAITING_GAP');
    global.MockTelephonyAdapter.prototype.initiateCall = origInit;
    const end = Date.now();

    const campRow = mockSS.getSheetByName('CAMPAIGNS').data[1];
    
    assert.strictEqual(campRow[3], 'COMPLETED'); // Campaign status should update to COMPLETED
    assert.strictEqual(campRow[7] + campRow[8], 7000); // Completed + Failed = 7000
    assert.strictEqual(mockSS.getSheetByName('CALL_LOG').data.length, 7001); // Header + 7000 logs

    console.log(`\n  >> Sheets Campaign Dry-Run (7,000 rows) completed in: ${(end - start) / 1000}s`);
  });

  it('should process batch queue using TelephonyAdapter abstraction', async () => {
    const mockAdapter = new MockTelephonyAdapter();
    const queueEngine = new CampaignQueueEngine(mockAdapter, {
      maxAttempts: 3,
      batchSize: 5,
      gapBetweenCallsMs: 0
    });

    const customers = [
      { id: '1', phone: '9999988888', customer_name: 'Rahul', greeting: 'Hi', status: 'PENDING', attempts: 0 },
      { id: '2', phone: '8888877777', customer_name: 'Amit', greeting: 'Hello', status: 'PENDING', attempts: 0 }
    ];

    const result = await queueEngine.processBatch(customers, 'APPROVED');
    assert.strictEqual(result.status, 'RUNNING');
    assert.strictEqual(result.processedCount, 2);

    assert.ok(customers[0].status === 'COMPLETED' || customers[0].status === 'FAILED');
    assert.ok(customers[1].status === 'COMPLETED' || customers[1].status === 'FAILED');
    assert.ok(customers[0].attempts === 1);
    assert.ok(customers[1].attempts === 1);
  });

  it('should poll for status before getting result', async () => {
    let polls = 0;
    class PollingMockAdapter extends MockTelephonyAdapter {
      async initiateCall(phone, context) { return 'run_poll'; }
      async getCallStatus(runId) {
        polls++;
        return polls >= 3;
      }
      async getCallResult(runId) { return { call_duration: 10, call_result: 'completed' }; }
    }
    const queueEngine = new CampaignQueueEngine(new PollingMockAdapter(), { maxAttempts: 3, batchSize: 1, gapBetweenCallsMs: 0 });
    const customers = [{ id: '1', phone: '9999988888', status: 'PENDING', attempts: 0 }];
    
    const origSetTimeout = global.setTimeout;
    global.setTimeout = (fn, ms) => fn(); // instant poll
    
    await queueEngine.processBatch(customers, 'APPROVED');
    
    global.setTimeout = origSetTimeout;
    
    assert.strictEqual(polls, 3);
    assert.strictEqual(customers[0].status, 'COMPLETED');
  });

  it('should mark customer FAILED on polling timeout', async () => {
    class TimeoutMockAdapter extends MockTelephonyAdapter {
      async initiateCall(phone, context) { return 'run_timeout'; }
      async getCallStatus(runId) { return false; }
      async getCallResult(runId) { throw new Error("Should not be called"); }
    }
    const queueEngine = new CampaignQueueEngine(new TimeoutMockAdapter(), { maxAttempts: 3, batchSize: 1, gapBetweenCallsMs: 0 });
    const customers = [{ id: '1', phone: '9999988888', status: 'PENDING', attempts: 0 }];
    
    const origSetTimeout = global.setTimeout;
    global.setTimeout = (fn, ms) => fn(); // instant poll
    
    await queueEngine.processBatch(customers, 'APPROVED');
    
    global.setTimeout = origSetTimeout;
    
    assert.strictEqual(customers[0].status, 'FAILED');
    assert.strictEqual(customers[0].error, 'Call polling timeout exceeded');
    assert.strictEqual(customers[0].attempts, 1);
  });

  it('should mark customer opt_out_status = YES when call result indicates opt_out or dnd', async () => {
    const custSheet = mockSS.getSheetByName('CUSTOMERS');
    custSheet.appendRow(['OPT-1', 'OptOutCust', '9999988888', 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', 'VALID', '']);
    CodeGS.createCampaign('CAMP-OPT', 'Festival', 'Greeting');
    mockSS.getSheetByName('CAMPAIGNS').data[1][3] = 'APPROVED';
    
    // Provide a mocked response straight from the standard mock adapter
    const origInitiateCall = global.MockTelephonyAdapter.prototype.initiateCall;
    global.MockTelephonyAdapter.prototype.initiateCall = async function(phone, context) {
      this.calls.set('opt_run_1', { phone, context, isCompleted: true, result: 'stop calling', duration: 5 });
      return 'opt_run_1';
    };
    
    let resOpt;
    mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(['active_run_id', 'next_call_after', 'daily_calls'].includes(r[0])) r[1] = ''; });
    do {
      mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(r[0] === 'next_call_after') r[1] = ''; });
      resOpt = await CodeGS.runCampaignBatch('CAMP-OPT');
    } while (resOpt.status === 'INITIATED' || resOpt.status === 'WAITING_GAP');
    
    global.MockTelephonyAdapter.prototype.initiateCall = origInitiateCall;
    
    const updatedCustData = mockSS.getSheetByName('CUSTOMERS').data;
    const logData = mockSS.getSheetByName('CALL_LOG').data;
    console.log("CALL LOG:", logData);
    const optCustomer = updatedCustData.find(row => row[0] === 'OPT-1');
    console.log("OPT CUSTOMER ROW:", optCustomer);
    assert.strictEqual(optCustomer[8], 'YES'); // opt_out_status
    assert.strictEqual(optCustomer[10], 'Campaign: CAMP-OPT'); // opt_out_source
    assert.strictEqual(optCustomer[11], 'SKIPPED'); // validation_status
  });

  it('should reset the test campaign TEST-RAKSHA-BANDHAN to APPROVED and clear queue', async () => {
    // Setup test customers
    const custSheet = mockSS.getSheetByName('CUSTOMERS');
    for (let i = 1; i <= 10; i++) {
      custSheet.appendRow([`C-${i}`, `Customer_${i}`, `99999${String(i).padStart(5, '0')}`, 'YES', 'WEB', '2026', 'Promo', 'YES', 'NO', '', '', 'VALID', '']);
    }

    // Setup test campaign
    CodeGS.createCampaign("TEST-RAKSHA-BANDHAN", "TEST - AME Bazaar", "Greeting");
    
    // Set completed counts and update status
    mockSS.getSheetByName('CAMPAIGNS').data[1][3] = 'COMPLETED';
    mockSS.getSheetByName('CAMPAIGNS').data[1][7] = 10;
    
    // Add dummy values to queue & log
    for (let i = 1; i <= 10; i++) {
      mockSS.getSheetByName('CALL_QUEUE').data[i][4] = 'COMPLETED';
      mockSS.getSheetByName('CALL_QUEUE').data[i][5] = 1;
    }
    mockSS.getSheetByName('CALL_LOG').appendRow([new Date().toISOString(), 'TEST-RAKSHA-BANDHAN', '1', 'SUCCESS', 15, 'completed', '']);

    // Perform reset
    CodeGS.resetTestCampaignForRetest();

    const campRow = mockSS.getSheetByName('CAMPAIGNS').data[1];
    assert.strictEqual(campRow[3], 'APPROVED');
    assert.strictEqual(campRow[7], 0);
    assert.strictEqual(campRow[8], 0);
    assert.strictEqual(campRow[9], 10);

    const queueRow = mockSS.getSheetByName('CALL_QUEUE').data[1];
    assert.strictEqual(queueRow[4], 'PENDING');
    assert.strictEqual(queueRow[5], 0);
    
    const logs = mockSS.getSheetByName('CALL_LOG').data;
    const matchingLogs = logs.filter(row => row[1] === 'TEST-RAKSHA-BANDHAN');
    assert.strictEqual(matchingLogs.length, 0);
  });

  it('should return LOCKED status when script lock cannot be acquired', async () => {
    global.LockService.lock.locked = true; // Pretend another run holds the lock
    const result = await CodeGS.runCampaignBatch('TEST-RAKSHA-BANDHAN');
    assert.strictEqual(result.status, 'LOCKED');
    assert.strictEqual(result.processed, 0);
    global.LockService.lock.locked = false; // Reset lock
  });

  it('should guarantee performOneClickLiveTest is mock-only and strictly preserves DRY_RUN=true with HTTP tripwire', async () => {
    // Install a tripwire on UrlFetchApp that explodes if any real HTTP request is dispatched
    let realHttpRequestAttempted = false;
    const origUrlFetch = global.UrlFetchApp;
    global.UrlFetchApp = {
      fetch: (url, opts) => {
        realHttpRequestAttempted = true;
        throw new Error(`CRITICAL TRIPWIRE BREACH: Real HTTP request attempted to ${url}!`);
      }
    };

    try {
      // Intentionally simulate DRY_RUN accidentally set to false
      CodeGS.DRY_RUN = false;

      // Reset test campaign to APPROVED
      CodeGS.resetTestCampaignForRetest();

      // Clear pacing locks
      mockSS.getSheetByName('SETTINGS').data.forEach(r => { if(['active_run_id', 'next_call_after', 'daily_calls'].includes(r[0])) r[1] = ''; });

      const result = await CodeGS.performOneClickLiveTest();

      // Tripwire must not have been tripped
      assert.strictEqual(realHttpRequestAttempted, false, 'Real HTTP request was attempted during performOneClickLiveTest!');

      // DRY_RUN must remain strictly true during and after execution
      assert.strictEqual(CodeGS.DRY_RUN, true, 'DRY_RUN must be enforced true');

      // Verify it routed safely through MockTelephonyAdapter
      if (result && result.status === 'INITIATED') {
        assert.ok(result.runId.startsWith('mock_run_'), 'Expected mock_run ID prefix, got: ' + result.runId);
      }

      // Verify buildAdapter() hard interlock: TEST-RAKSHA-BANDHAN rejects DograhTelephonyAdapter if DRY_RUN is false
      CodeGS.DRY_RUN = false;
      let buildAdapterBlocked = false;
      try {
        await CodeGS.runCampaignBatch('TEST-RAKSHA-BANDHAN');
      } catch (err) {
        if (err.message.includes('TEST-RAKSHA-BANDHAN is strictly mock-only')) {
          buildAdapterBlocked = true;
        }
      }
      assert.strictEqual(buildAdapterBlocked, true, 'buildAdapter must block TEST-RAKSHA-BANDHAN when DRY_RUN is false');

      // Verify direct DograhTelephonyAdapter calls are blocked by Level 3 guard when DRY_RUN is true
      CodeGS.DRY_RUN = true;
      const directAdapter = new global.DograhTelephonyAdapter({ apiEndpoint: 'https://dograh.invalid', apiKey: 'KEY', workflowId: 1 });
      let directInitiateBlocked = false;
      try {
        await directAdapter.initiateCall('9999988888', {});
      } catch (err) {
        if (err.message.includes('CRITICAL SAFETY BLOCK')) directInitiateBlocked = true;
      }
      assert.strictEqual(directInitiateBlocked, true, 'DograhTelephonyAdapter.initiateCall must block when DRY_RUN is true');

      let directStatusBlocked = false;
      try {
        await directAdapter.getCallStatus('WR-TEL-OUT-123');
      } catch (err) {
        if (err.message.includes('CRITICAL SAFETY BLOCK')) directStatusBlocked = true;
      }
      assert.strictEqual(directStatusBlocked, true, 'DograhTelephonyAdapter.getCallStatus must block when DRY_RUN is true');

      let directResultBlocked = false;
      try {
        await directAdapter.getCallResult('WR-TEL-OUT-123');
      } catch (err) {
        if (err.message.includes('CRITICAL SAFETY BLOCK')) directResultBlocked = true;
      }
      assert.strictEqual(directResultBlocked, true, 'DograhTelephonyAdapter.getCallResult must block when DRY_RUN is true');
      assert.strictEqual(realHttpRequestAttempted, false, 'Tripwire was tripped during direct Dograh calls!');
    } finally {
      CodeGS.DRY_RUN = true;
      global.UrlFetchApp = origUrlFetch;
    }
  });
});

