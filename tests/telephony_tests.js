const assert = require('assert');
const MockTelephonyAdapter = require('../integration/telephony/mock_adapter');
const CampaignQueueEngine = require('../google-apps-script/campaign_queue');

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

describe('AME Bazaar Campaign Engine Tests', () => {
  let adapter;
  let engine;

  beforeEach(() => {
    adapter = new MockTelephonyAdapter();
    engine = new CampaignQueueEngine(adapter, {
      maxAttempts: 3,
      batchSize: 5,
      gapBetweenCallsMs: 0 // Disable delay for fast execution in tests
    });
  });

  it('should validate and normalize phone numbers', () => {
    assert.strictEqual(engine.validatePhoneNumber('+91 99999-88888'), '+919999988888');
    assert.strictEqual(engine.validatePhoneNumber('invalid-phone'), false);
  });

  it('should prevent duplicate customers based on normalized phone numbers', () => {
    const rawList = [
      { customer_id: '1', customer_name: 'Rahul', phone: '+919999988888', status: 'PENDING' },
      { customer_id: '2', customer_name: 'Amit', phone: '+919999988888', status: 'PENDING' },
      { customer_id: '3', customer_name: 'Vikram', phone: '+918888877777', status: 'PENDING' }
    ];

    const { uniqueList, duplicates } = engine.deduplicateList(rawList);
    assert.strictEqual(uniqueList.filter(c => c.status !== 'SKIPPED').length, 2);
    assert.strictEqual(duplicates.length, 1);
    assert.strictEqual(duplicates[0].error, 'Duplicate Customer Entry');
  });

  it('should honor the human approval gate', async () => {
    const customers = [
      { customer_id: '1', customer_name: 'Rahul', phone: '+919999988888', status: 'PENDING', greeting: 'Hi' }
    ];

    // Try processing with UNAPPROVED gate
    let result = await engine.processBatch(customers, 'PENDING');
    assert.strictEqual(result.status, 'PAUSED');
    assert.strictEqual(customers[0].status, 'PENDING');

    // Run again with APPROVED gate
    result = await engine.processBatch(customers, 'APPROVED');
    assert.strictEqual(result.status, 'RUNNING');
    assert.ok(['COMPLETED', 'FAILED'].includes(customers[0].status));
  });

  it('should respect retry policy and maximum attempts', async () => {
    const customer = { 
      customer_id: '1', 
      customer_name: 'Rahul', 
      phone: '+919999988888', 
      status: 'FAILED', 
      attempts: 3, 
      greeting: 'Hi' 
    };

    const customers = [customer];
    const result = await engine.processBatch(customers, 'APPROVED');
    
    // Since attempts is at max limit, no calls should occur
    assert.strictEqual(result.processedCount, 0);
    assert.strictEqual(customer.attempts, 3); // Unchanged
  });

  it('should successfully run a 7,000-customer dry-run simulation', async () => {
    // Generate 7,000 mock customers
    const bigCampaign = [];
    for (let i = 1; i <= 7000; i++) {
      bigCampaign.push({
        customer_id: `c_${i}`,
        customer_name: `Customer_${i}`,
        phone: `+9199999${String(i).padStart(5, '0')}`,
        status: 'PENDING',
        attempts: 0,
        greeting: `Namaste Customer_${i}`
      });
    }

    // Set batch size to 7,000 for full simulation
    engine.batchSize = 7000;

    const start = Date.now();
    const result = await engine.processBatch(bigCampaign, 'APPROVED');
    const end = Date.now();

    assert.strictEqual(result.processedCount, 7000);
    assert.strictEqual(bigCampaign.filter(c => c.status === 'COMPLETED').length + 
                       bigCampaign.filter(c => c.status === 'FAILED').length, 7000);
    
    console.log(`\n  >> Simulating 7,000 calls completed in: ${(end - start) / 1000}s`);
    
    // Ensure all mocked calls did not contact any actual API endpoints
    assert.strictEqual(adapter.calls.size, 7000);
    for (const [runId, call] of adapter.calls.entries()) {
      assert.ok(runId.startsWith('mock_run_'));
      assert.ok(call.duration >= 0);
    }
  });
});
