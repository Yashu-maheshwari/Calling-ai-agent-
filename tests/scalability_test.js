const assert = require('assert');
const CodeGS = require('../google-apps-script/Code.js');

class MockRange {
  constructor(sheet) {
    this.sheet = sheet;
  }
  setValue(val) {
    // No-op for high speed testing
  }
  setFontWeight() {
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
    this.data.push(arr);
  }
  getDataRange() {
    return new MockRange(this);
  }
  getRange(r, c) {
    const range = new MockRange(this);
    range.row = r;
    range.col = c;
    return range;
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

function runBenchmark(count) {
  const mockSS = new MockSpreadsheet();
  global.SpreadsheetApp = mockSS;
  CodeGS.setupSheets();
  const custSheet = mockSS.getSheetByName('CUSTOMERS');

  console.log(`\nGenerating ${count} mock customer records...`);
  const initialMem = process.memoryUsage().heapUsed;
  const startGen = Date.now();

  for (let i = 1; i <= count; i++) {
    custSheet.appendRow([
      `C-${i}`,
      `Customer_${i}`,
      `99999${String(i % 100000).padStart(5, '0')}`,
      'YES',
      'YES',
      '',
      ''
    ]);
  }
  const endGen = Date.now();

  console.log(`- Generation time: ${(endGen - startGen) / 1000}s`);

  // Run validation
  const startVal = Date.now();
  CodeGS.validateCustomers();
  const endVal = Date.now();
  console.log(`- Validation time: ${(endVal - startVal) / 1000}s`);

  // Run deduplication
  const startDed = Date.now();
  CodeGS.deduplicateCustomers();
  const endDed = Date.now();
  console.log(`- Deduplication time: ${(endDed - startDed) / 1000}s`);

  const finalMem = process.memoryUsage().heapUsed;
  const memUsedMB = Math.round((finalMem - initialMem) / 1024 / 1024);
  console.log(`- Estimated Heap Memory Used: ${memUsedMB} MB`);
}

console.log('==========================================');
console.log('  AME Bazaar Database Scalability Audit   ');
console.log('==========================================');

const counts = [7000, 25000, 50000, 100000];
for (const count of counts) {
  runBenchmark(count);
}
console.log('\nAudit Completed.');
