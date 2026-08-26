/**
 * AME Bazaar Outbound Calling Campaign Manager
 * This file is designed for Google Apps Script.
 */

// Node test imports
if (typeof module !== 'undefined' && module.exports) {
  global.CampaignQueueEngine = require('./campaign_queue');
  const adapters = require('./adapters');
  global.MockTelephonyAdapter = adapters.MockTelephonyAdapter;
  global.DograhTelephonyAdapter = adapters.DograhTelephonyAdapter;
}

// Global config variables
var SPREADSHEET_ID = "1ApE131sBz-cbHDdYAhoRjrubBuQS09GVkEA1Y7mESHU";

function getSpreadsheet() {
  if (SPREADSHEET_ID && SPREADSHEET_ID !== "YOUR_SPREADSHEET_ID_HERE") {
    return SpreadsheetApp.openById(SPREADSHEET_ID);
  }
  return SpreadsheetApp.getActiveSpreadsheet();
}

var DRY_RUN = true;

function setupSheets() {
  var ss = getSpreadsheet();
  var sheets = {
    "CUSTOMERS": ["customer_id", "customer_name", "phone", "consent_status", "active", "validation_status", "error"],
    "CAMPAIGNS": ["campaign_id", "campaign_name", "greeting", "status", "created_at", "approved_at", "total_customers", "completed", "failed", "pending"],
    "CALL_QUEUE": ["queue_id", "campaign_id", "customer_id", "phone", "status", "attempts", "last_attempt", "next_attempt", "result", "error"],
    "CALL_LOG": ["timestamp", "campaign_id", "customer_id", "status", "duration", "result", "error"],
    "SETTINGS": ["key", "value"]
  };
  for (var name in sheets) {
    var sheet = ss.getSheetByName(name);
    if (!sheet) sheet = ss.insertSheet(name);
    sheet.clear();
    sheet.appendRow(sheets[name]);
    sheet.getRange(1, 1, 1, sheets[name].length).setFontWeight("bold");
  }
  var settingsSheet = ss.getSheetByName("SETTINGS");
  settingsSheet.appendRow(["dry_run", "true"]);
  settingsSheet.appendRow(["max_attempts", "3"]);
  settingsSheet.appendRow(["batch_size", "10"]);
  settingsSheet.appendRow(["gap_seconds", "0"]);
  settingsSheet.appendRow(["start_time", "09:00"]);
  settingsSheet.appendRow(["end_time", "20:00"]);
}

function validateIndianMobile(phone) {
  if (!phone) return null;
  var clean = String(phone).replace(/[\s\-\(\)]/g, '');
  if (clean.substring(0, 3) === "+91") clean = clean.substring(3);
  else if (clean.substring(0, 2) === "91") clean = clean.substring(2);
  else if (clean.charAt(0) === "0") clean = clean.substring(1);
  return /^[6-9]\d{9}$/.test(clean) ? "+91" + clean : null;
}

function validateCustomers() {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CUSTOMERS");
  if (!sheet) return;
  var data = sheet.getDataRange().getValues();
  for (var i = 1; i < data.length; i++) {
    var phone = data[i][2];
    var consent = String(data[i][3]).toUpperCase();
    var active = String(data[i][4]).toUpperCase();
    var normalizedPhone = validateIndianMobile(phone);
    if (!normalizedPhone) {
      sheet.getRange(i + 1, 6).setValue("INVALID");
      sheet.getRange(i + 1, 7).setValue("Invalid Indian mobile number format");
    } else if (consent !== "YES" && consent !== "TRUE") {
      sheet.getRange(i + 1, 6).setValue("SKIPPED");
      sheet.getRange(i + 1, 7).setValue("No customer consent");
    } else if (active !== "YES" && active !== "TRUE") {
      sheet.getRange(i + 1, 6).setValue("SKIPPED");
      sheet.getRange(i + 1, 7).setValue("Customer is inactive");
    } else {
      sheet.getRange(i + 1, 6).setValue("VALID");
      sheet.getRange(i + 1, 7).setValue("");
      sheet.getRange(i + 1, 3).setValue(normalizedPhone);
    }
  }
}

function deduplicateCustomers() {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CUSTOMERS");
  if (!sheet) return;
  var data = sheet.getDataRange().getValues();
  var seen = {};
  for (var i = 1; i < data.length; i++) {
    var phone = data[i][2];
    var status = data[i][5];
    if (status !== "VALID") continue;
    if (seen[phone]) {
      sheet.getRange(i + 1, 6).setValue("DUPLICATE");
      sheet.getRange(i + 1, 7).setValue("Duplicate customer entry based on phone");
    } else seen[phone] = true;
  }
}

function createCampaign(campaignId, name, greeting) {
  var ss = getSpreadsheet();
  var compSheet = ss.getSheetByName("CAMPAIGNS");
  compSheet.appendRow([campaignId, name, greeting, "DRAFT", new Date().toISOString(), "", 0, 0, 0, 0]);
  var custSheet = ss.getSheetByName("CUSTOMERS");
  var queueSheet = ss.getSheetByName("CALL_QUEUE");
  var custData = custSheet.getDataRange().getValues();
  var total = 0;
  for (var i = 1; i < custData.length; i++) {
    if (custData[i][5] === "VALID") {
      queueSheet.appendRow(["Q-" + campaignId + "-" + custData[i][0], campaignId, custData[i][0], custData[i][2], "PENDING", 0, "", "", "", ""]);
      total++;
    }
  }
  var compData = compSheet.getDataRange().getValues();
  for (var j = 1; j < compData.length; j++) {
    if (compData[j][0] === campaignId) {
      compSheet.getRange(j + 1, 7).setValue(total);
      compSheet.getRange(j + 1, 10).setValue(total);
      break;
    }
  }
}

function approveCampaign(campaignId) {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CAMPAIGNS");
  var data = sheet.getDataRange().getValues();
  for (var i = 1; i < data.length; i++) {
    if (data[i][0] === campaignId) {
      sheet.getRange(i + 1, 4).setValue("APPROVED");
      sheet.getRange(i + 1, 6).setValue(new Date().toISOString());
      break;
    }
  }
}

function pauseCampaign(campaignId) {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CAMPAIGNS");
  var data = sheet.getDataRange().getValues();
  for (var i = 1; i < data.length; i++) {
    if (data[i][0] === campaignId) { sheet.getRange(i + 1, 4).setValue("PAUSED"); break; }
  }
}

function resumeCampaign(campaignId) {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CAMPAIGNS");
  var data = sheet.getDataRange().getValues();
  for (var i = 1; i < data.length; i++) {
    if (data[i][0] === campaignId) { sheet.getRange(i + 1, 4).setValue("RUNNING"); break; }
  }
}

function readScriptProperty(name) {
  if (typeof PropertiesService === 'undefined') return '';
  return PropertiesService.getScriptProperties().getProperty(name) || '';
}

/**
 * Campaign execution path. The queue engine never selects a provider itself.
 * DRY_RUN is the authoritative current safety switch.
 */
async function runCampaignBatch(campaignId) {
  var lock;
  if (typeof LockService !== 'undefined') {
    lock = LockService.getScriptLock();
    try {
      var hasLock = lock.tryLock(10000); // 10 seconds timeout
      if (!hasLock) {
        if (typeof Logger !== 'undefined') Logger.log("Could not acquire script lock. Another execution is in progress.");
        return { status: "LOCKED", message: "Concurrent execution block. Lock not acquired.", processed: 0 };
      }
    } catch (e) {
      if (typeof Logger !== 'undefined') Logger.log("Lock acquisition error: " + e.message);
      return { status: "LOCKED", message: "Lock error: " + e.message, processed: 0 };
    }
  }

  try {
    var ss = getSpreadsheet();
    var settingsSheet = ss.getSheetByName("SETTINGS");
    var settingsData = settingsSheet.getDataRange().getValues();
    var settings = {};
    for (var i = 1; i < settingsData.length; i++) {
      var key = String(settingsData[i][0] || '').trim().toLowerCase();
      if (key) settings[key] = settingsData[i][1];
    }

    campaignId = campaignId || settings["active_campaign_id"];
    var campSheet = ss.getSheetByName("CAMPAIGNS");
    var campData = campSheet.getDataRange().getValues();
    if (!campaignId && campData.length > 1) campaignId = campData[campData.length - 1][0];

    var maxAttempts = Number(settings["max_attempts"] || 3);
    if (isNaN(maxAttempts) || maxAttempts <= 0) maxAttempts = 3;

    var rawBatch = settings["batch_size"];
    var batchSize = 10; // safe default
    if (rawBatch !== undefined && rawBatch !== null) {
      var parsedBatch = parseInt(String(rawBatch).trim(), 10);
      if (!isNaN(parsedBatch) && parsedBatch > 0) {
        batchSize = parsedBatch;
      }
    }
    if (typeof Logger !== 'undefined') Logger.log("Resolved batch_size at runtime: " + batchSize);

    var isApproved = false;
    var campRowIdx = -1;
    var greeting = "";

    for (var j = 1; j < campData.length; j++) {
      if (campData[j][0] === campaignId) {
        var normStatus = String(campData[j][3]).trim().toUpperCase();
        if (normStatus === "APPROVED" || normStatus === "RUNNING") {
          isApproved = true;
          campRowIdx = j + 1;
          greeting = campData[j][2];
          campSheet.getRange(campRowIdx, 4).setValue("RUNNING");
        }
        break;
      }
    }
    if (!isApproved) return { status: "PAUSED", provider: DRY_RUN ? "MOCK" : "DOGRAH", dryRun: DRY_RUN, processed: 0 };

    var queueSheet = ss.getSheetByName("CALL_QUEUE");
    var queueData = queueSheet.getDataRange().getValues();
    var logSheet = ss.getSheetByName("CALL_LOG");
    var customers = [];

    for (var temp = 1; temp < queueData.length; temp++) {
      var rawQCampId = queueData[temp][1];
      var rawQStatus = String(queueData[temp][4]).trim().toUpperCase();
      var rawQAttempts = Number(queueData[temp][5] || 0);
      if (String(rawQCampId).trim() !== String(campaignId).trim()) continue;
      if (rawQStatus === "PENDING" || (rawQStatus === "FAILED" && rawQAttempts < maxAttempts)) {
        customers.push({
          id: queueData[temp][2],
          phone: queueData[temp][3],
          customer_name: "Customer " + queueData[temp][2],
          greeting: greeting,
          status: rawQStatus,
          attempts: rawQAttempts,
          call_duration: 0,
          call_result: "",
          error: "",
          rowIndex: temp + 1
        });
      }
      if (customers.length >= batchSize) break;
    }

    // Safety rule: settings cannot override DRY_RUN=true. Live mode reads credentials only from Script Properties.
    var adapter;
    if (DRY_RUN === true) {
      adapter = new MockTelephonyAdapter();
    } else {
      var apiEndpoint = readScriptProperty('DOGRAH_API_ENDPOINT');
      var apiKey = readScriptProperty('DOGRAH_API_KEY');
      var workflowId = Number(readScriptProperty('DOGRAH_WORKFLOW_ID') || 1);
      if (!apiEndpoint || !apiKey) throw new Error('Dograh API endpoint/key are not configured in Script Properties');
      adapter = new DograhTelephonyAdapter({ apiEndpoint: apiEndpoint, apiKey: apiKey, workflowId: workflowId });
    }

    var queueEngine = new CampaignQueueEngine(adapter, {
      maxAttempts: maxAttempts,
      batchSize: batchSize,
      gapBetweenCallsMs: 0
    });

    await queueEngine.processBatch(customers, "APPROVED");

    for (var k = 0; k < customers.length; k++) {
      var customer = customers[k];
      if (customer.status !== "COMPLETED" && customer.status !== "FAILED") continue;
      var row = customer.rowIndex;
      queueSheet.getRange(row, 5).setValue(customer.status);
      queueSheet.getRange(row, 6).setValue(customer.attempts);
      queueSheet.getRange(row, 7).setValue(new Date().toISOString());
      queueSheet.getRange(row, 9).setValue(customer.call_result || "error");
      queueSheet.getRange(row, 10).setValue(customer.error || "");
      logSheet.appendRow([
        new Date().toISOString(), campaignId, customer.id,
        customer.status === "COMPLETED" ? "SUCCESS" : "FAILED",
        customer.call_duration || 0, customer.call_result || "error", customer.error || ""
      ]);
    }

    getCampaignStatus(campaignId);
    if (typeof SpreadsheetApp !== 'undefined' && typeof SpreadsheetApp.flush === 'function') SpreadsheetApp.flush();
    return { status: "RUNNING", provider: DRY_RUN ? "MOCK" : "DOGRAH", dryRun: DRY_RUN, processed: customers.length };
  } finally {
    if (lock && typeof LockService !== 'undefined') {
      lock.releaseLock();
    }
  }
}

function getCampaignStatus(campaignId) {
  var ss = getSpreadsheet();
  var queueData = ss.getSheetByName("CALL_QUEUE").getDataRange().getValues();
  var completed = 0, failed = 0, pending = 0;
  for (var i = 1; i < queueData.length; i++) {
    if (queueData[i][1] !== campaignId) continue;
    var status = String(queueData[i][4]).trim().toUpperCase();
    if (status === "COMPLETED") completed++;
    else if (status === "FAILED") failed++;
    else if (status === "PENDING") pending++;
  }
  var campSheet = ss.getSheetByName("CAMPAIGNS");
  var campData = campSheet.getDataRange().getValues();
  for (var j = 1; j < campData.length; j++) {
    if (campData[j][0] === campaignId) {
      campSheet.getRange(j + 1, 8).setValue(completed);
      campSheet.getRange(j + 1, 9).setValue(failed);
      campSheet.getRange(j + 1, 10).setValue(pending);
      if (pending === 0 && completed + failed > 0) campSheet.getRange(j + 1, 4).setValue("COMPLETED");
      break;
    }
  }
}

function resetDryRun(campaignId) {
  var ss = getSpreadsheet();
  var queueSheet = ss.getSheetByName("CALL_QUEUE");
  var queueData = queueSheet.getDataRange().getValues();
  for (var i = 1; i < queueData.length; i++) {
    if (queueData[i][1] === campaignId) {
      queueSheet.getRange(i + 1, 5).setValue("PENDING");
      queueSheet.getRange(i + 1, 6).setValue(0);
      queueSheet.getRange(i + 1, 7).setValue("");
      queueSheet.getRange(i + 1, 9).setValue("");
      queueSheet.getRange(i + 1, 10).setValue("");
    }
  }
  var logSheet = ss.getSheetByName("CALL_LOG");
  var logData = logSheet.getDataRange().getValues();
  for (var j = logData.length - 1; j >= 1; j--) if (logData[j][1] === campaignId) logSheet.deleteRow(j + 1);
  var campSheet = ss.getSheetByName("CAMPAIGNS");
  var campData = campSheet.getDataRange().getValues();
  for (var k = 1; k < campData.length; k++) {
    if (campData[k][0] === campaignId) {
      campSheet.getRange(k + 1, 4).setValue("DRAFT");
      campSheet.getRange(k + 1, 6).setValue("");
      campSheet.getRange(k + 1, 8).setValue(0);
      campSheet.getRange(k + 1, 9).setValue(0);
      campSheet.getRange(k + 1, 10).setValue(campData[k][6]);
      break;
    }
  }
  if (typeof SpreadsheetApp !== 'undefined' && typeof SpreadsheetApp.flush === 'function') SpreadsheetApp.flush();
}

function resetTestCampaignForRetest() {
  resetDryRun("TEST-RAKSHA-BANDHAN");
  
  var ss = getSpreadsheet();
  var campSheet = ss.getSheetByName("CAMPAIGNS");
  var campData = campSheet.getDataRange().getValues();
  for (var k = 1; k < campData.length; k++) {
    if (campData[k][0] === "TEST-RAKSHA-BANDHAN") {
      campSheet.getRange(k + 1, 4).setValue("APPROVED");
      campSheet.getRange(k + 1, 10).setValue(10);
      break;
    }
  }
  if (typeof SpreadsheetApp !== 'undefined' && typeof SpreadsheetApp.flush === 'function') SpreadsheetApp.flush();
}

function runTestCampaignCreation() {
  createCampaign("TEST-RAKSHA-BANDHAN", "TEST - AME Bazaar Raksha Bandhan", "Namaste ji, main AME Bazaar ki taraf se bol raha hoon. Aapko aur aapke parivaar ko Raksha Bandhan ki bahut-bahut shubhkamnayein.");
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    DRY_RUN: DRY_RUN,
    setupSheets: setupSheets,
    validateIndianMobile: validateIndianMobile,
    validateCustomers: validateCustomers,
    deduplicateCustomers: deduplicateCustomers,
    createCampaign: createCampaign,
    approveCampaign: approveCampaign,
    pauseCampaign: pauseCampaign,
    resumeCampaign: resumeCampaign,
    runCampaignBatch: runCampaignBatch,
    getCampaignStatus: getCampaignStatus,
    resetDryRun: resetDryRun,
    resetTestCampaignForRetest: resetTestCampaignForRetest,
    readScriptProperty: readScriptProperty
  };
}
