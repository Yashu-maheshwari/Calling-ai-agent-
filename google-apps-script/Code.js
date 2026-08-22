/**
 * AME Bazaar Outbound Calling Campaign Manager
 * This file is designed for Google Apps Script.
 */

// Node test imports
if (typeof module !== 'undefined' && module.exports) {
  var CampaignQueueEngine = require('./campaign_queue');
  var adapters = require('./adapters');
  var MockTelephonyAdapter = adapters.MockTelephonyAdapter;
  var DograhTelephonyAdapter = adapters.DograhTelephonyAdapter;
}

// Global config variables
// Configurable Spreadsheet ID for standalone deployments
var SPREADSHEET_ID = "1ApE131sBz-cbHDdYAhoRjrubBuQS09GVkEA1Y7mESHU";

/**
 * Returns the spreadsheet to operate on.
 * Falls back to active spreadsheet if script is container-bound.
 */
function getSpreadsheet() {
  if (SPREADSHEET_ID && SPREADSHEET_ID !== "YOUR_SPREADSHEET_ID_HERE") {
    return SpreadsheetApp.openById(SPREADSHEET_ID);
  }
  return SpreadsheetApp.getActiveSpreadsheet();
}

var DRY_RUN = true;

/**
 * Creates and sets up the required sheets and headers.
 */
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
    if (!sheet) {
      sheet = ss.insertSheet(name);
    }
    sheet.clear();
    sheet.appendRow(sheets[name]);
    sheet.getRange(1, 1, 1, sheets[name].length).setFontWeight("bold");
  }
  
  // Set default settings
  var settingsSheet = ss.getSheetByName("SETTINGS");
  settingsSheet.appendRow(["dry_run", "true"]);
  settingsSheet.appendRow(["max_attempts", "3"]);
  settingsSheet.appendRow(["batch_size", "10"]);
  settingsSheet.appendRow(["gap_seconds", "0"]);
  settingsSheet.appendRow(["start_time", "09:00"]);
  settingsSheet.appendRow(["end_time", "20:00"]);
}

/**
 * Validates and normalizes phone numbers for Indian formatting.
 */
function validateIndianMobile(phone) {
  if (!phone) return null;
  // Strip spaces, dashes, parentheses
  var clean = String(phone).replace(/[\s\-\(\)]/g, '');
  
  // Clean prefix: e.g. 0 or 91
  if (clean.substring(0, 3) === "+91") {
    clean = clean.substring(3);
  } else if (clean.substring(0, 2) === "91") {
    clean = clean.substring(2);
  } else if (clean.charAt(0) === "0") {
    clean = clean.substring(1);
  }
  
  // Valid Indian mobile numbers are exactly 10 digits starting with 6, 7, 8, or 9
  var regex = /^[6-9]\d{9}$/;
  return regex.test(clean) ? "+91" + clean : null;
}

/**
 * Validates all customer entries in the CUSTOMERS sheet.
 */
function validateCustomers() {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CUSTOMERS");
  if (!sheet) return;
  
  var data = sheet.getDataRange().getValues();
  // Header: customer_id (0), customer_name (1), phone (2), consent_status (3), active (4), validation_status (5), error (6)
  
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
      sheet.getRange(i + 1, 3).setValue(normalizedPhone); // Update normalized format
    }
  }
}

/**
 * Detects and marks duplicates in the CUSTOMERS sheet.
 */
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
    } else {
      seen[phone] = true;
    }
  }
}

/**
 * Creates a new campaign record and populates the CALL_QUEUE.
 */
function createCampaign(campaignId, name, greeting) {
  var ss = getSpreadsheet();
  
  // 1. Add Campaign entry
  var compSheet = ss.getSheetByName("CAMPAIGNS");
  compSheet.appendRow([
    campaignId,
    name,
    greeting,
    "DRAFT",
    new Date().toISOString(),
    "", // approved_at
    0, // total
    0, // completed
    0, // failed
    0  // pending
  ]);
  
  // 2. Populate queue from VALID customers
  var custSheet = ss.getSheetByName("CUSTOMERS");
  var queueSheet = ss.getSheetByName("CALL_QUEUE");
  
  var custData = custSheet.getDataRange().getValues();
  var total = 0;
  
  for (var i = 1; i < custData.length; i++) {
    if (custData[i][5] === "VALID") {
      var queueId = "Q-" + campaignId + "-" + custData[i][0];
      queueSheet.appendRow([
        queueId,
        campaignId,
        custData[i][0], // customer_id
        custData[i][2], // phone
        "PENDING",
        0, // attempts
        "", // last_attempt
        "", // next_attempt
        "", // result
        ""  // error
      ]);
      total++;
    }
  }
  
  // Update total count in Campaign sheet
  var compData = compSheet.getDataRange().getValues();
  for (var j = 1; j < compData.length; j++) {
    if (compData[j][0] === campaignId) {
      compSheet.getRange(j + 1, 7).setValue(total);
      compSheet.getRange(j + 1, 10).setValue(total);
      break;
    }
  }
}

/**
 * Approves a campaign to enable execution.
 */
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

/**
 * Pauses a campaign batch.
 */
function pauseCampaign(campaignId) {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CAMPAIGNS");
  var data = sheet.getDataRange().getValues();
  
  for (var i = 1; i < data.length; i++) {
    if (data[i][0] === campaignId) {
      sheet.getRange(i + 1, 4).setValue("PAUSED");
      break;
    }
  }
}

/**
 * Resumes a paused campaign.
 */
function resumeCampaign(campaignId) {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CAMPAIGNS");
  var data = sheet.getDataRange().getValues();
  
  for (var i = 1; i < data.length; i++) {
    if (data[i][0] === campaignId) {
      sheet.getRange(i + 1, 4).setValue("RUNNING");
      break;
    }
  }
}

/**
 * Runs a single campaign batch using simulated mock adapter results.
 */
async function runCampaignBatch(campaignId) {
  var ss = getSpreadsheet();
  
  // Check settings
  var settingsSheet = ss.getSheetByName("SETTINGS");
  var settingsData = settingsSheet.getDataRange().getValues();
  var settings = {};
  for (var i = 1; i < settingsData.length; i++) {
    settings[settingsData[i][0]] = settingsData[i][1];
  }
  
  // Parameter fallback logic for direct GUI run
  campaignId = campaignId || settings["active_campaign_id"];
  
  var campSheet = ss.getSheetByName("CAMPAIGNS");
  var campData = campSheet.getDataRange().getValues();
  
  if (!campaignId && campData.length > 1) {
    campaignId = campData[campData.length - 1][0]; // Fallback to the latest campaign row
  }
  
  Logger.log("Diagnostic: runCampaignBatch called with campaignId=" + campaignId + " (type: " + typeof campaignId + ")");
  Logger.log("Diagnostic: target Spreadsheet ID=" + SPREADSHEET_ID);
  
  var maxAttempts = Number(settings["max_attempts"] || 3);
  var batchSize = Number(settings["batch_size"] || 10);
  
  // Verify Campaign is APPROVED/RUNNING
  var isApproved = false;
  var campRowIdx = -1;
  var greeting = "";
  
  for (var j = 1; j < campData.length; j++) {
    var rawCampId = campData[j][0];
    var rawStatus = campData[j][3];
    Logger.log("Diagnostic: Checking campaign row " + (j + 1) + ". ID=" + rawCampId + ", status=" + JSON.stringify(rawStatus) + " (type: " + typeof rawStatus + ", length: " + (rawStatus ? String(rawStatus).length : 0) + ")");
    
    if (rawCampId === campaignId) {
      var normStatus = String(rawStatus).trim().toUpperCase();
      if (normStatus === "APPROVED" || normStatus === "RUNNING") {
        isApproved = true;
        campRowIdx = j + 1;
        greeting = campData[j][2];
        campSheet.getRange(campRowIdx, 4).setValue("RUNNING");
      }
      break;
    }
  }
  
  if (!isApproved) {
    Logger.log("Campaign must be approved before running.");
    return;
  }
  
  var queueSheet = ss.getSheetByName("CALL_QUEUE");
  var queueData = queueSheet.getDataRange().getValues();
  var logSheet = ss.getSheetByName("CALL_LOG");
  
  Logger.log("Diagnostic: CALL_QUEUE total rows in sheet: " + queueData.length);
  var matchingCampaignFound = 0;
  var eligibleRows = 0;
  
  var customers = [];
  
  for (var temp = 1; temp < queueData.length; temp++) {
    var rawQCampId = queueData[temp][1];
    var rawQStatus = queueData[temp][4];
    var rawQAttempts = Number(queueData[temp][5] || 0);
    if (String(rawQCampId).trim() === String(campaignId).trim()) {
      matchingCampaignFound++;
      var normRawQStatus = String(rawQStatus).trim().toUpperCase();
      if (normRawQStatus === "PENDING" || (normRawQStatus === "FAILED" && rawQAttempts < maxAttempts)) {
        eligibleRows++;
        customers.push({
          id: queueData[temp][2], // customer_id
          phone: queueData[temp][3],
          customer_name: "Customer " + queueData[temp][2],
          greeting: greeting,
          status: normRawQStatus,
          attempts: rawQAttempts,
          call_duration: 0,
          call_result: "",
          error: "",
          rowIndex: temp + 1
        });
      }
    }
  }
  Logger.log("Diagnostic: Matching campaign rows found: " + matchingCampaignFound + ", eligible rows to process: " + eligibleRows + ", batch size limit: " + batchSize);
  
  // Choose dynamic adapter
  var isDryRun = String(settings["dry_run"] || DRY_RUN).trim().toLowerCase() === "true";
  var adapter;
  
  if (isDryRun) {
    adapter = new MockTelephonyAdapter();
    Logger.log("Diagnostic: Using MockTelephonyAdapter for dry-run mode.");
  } else {
    var apiEndpoint = settings["dograh_api_endpoint"];
    var apiKey = settings["dograh_api_key"];
    var workflowId = Number(settings["workflow_id"] || 1);
    
    if (!apiEndpoint || !apiKey) {
      Logger.log("Error: dograh_api_endpoint and dograh_api_key must be configured in SETTINGS for live calling.");
      return;
    }
    
    adapter = new DograhTelephonyAdapter({
      apiEndpoint: apiEndpoint,
      apiKey: apiKey,
      workflowId: workflowId
    });
    Logger.log("Diagnostic: Using DograhTelephonyAdapter for live API mode.");
  }
  
  var queueEngine = new CampaignQueueEngine(adapter, {
    maxAttempts: maxAttempts,
    batchSize: batchSize,
    gapBetweenCallsMs: 0
  });
  
  // Process the batch
  await queueEngine.processBatch(customers, "APPROVED");
  
  // Write the results back to Google Sheets
  for (var k = 0; k < customers.length; k++) {
    var customer = customers[k];
    if (customer.status === "COMPLETED" || customer.status === "FAILED") {
      var row = customer.rowIndex;
      
      // Update queue details
      queueSheet.getRange(row, 5).setValue(customer.status);
      queueSheet.getRange(row, 6).setValue(customer.attempts);
      queueSheet.getRange(row, 7).setValue(new Date().toISOString());
      queueSheet.getRange(row, 9).setValue(customer.call_result || "error");
      queueSheet.getRange(row, 10).setValue(customer.error || "");
      
      // Log entries
      logSheet.appendRow([
        new Date().toISOString(),
        campaignId,
        customer.id,
        customer.status === "COMPLETED" ? "SUCCESS" : "FAILED",
        customer.call_duration || 0,
        customer.call_result || "error",
        customer.error || ""
      ]);
    }
  }
  
  // Refresh and update campaign statistics
  getCampaignStatus(campaignId);
}

/**
 * Computes campaign stats from call queue and updates the dashboard row.
 */
function getCampaignStatus(campaignId) {
  var ss = getSpreadsheet();
  var queueSheet = ss.getSheetByName("CALL_QUEUE");
  var queueData = queueSheet.getDataRange().getValues();
  
  var completed = 0;
  var failed = 0;
  var pending = 0;
  
  for (var i = 1; i < queueData.length; i++) {
    if (queueData[i][1] === campaignId) {
      var status = queueData[i][4];
      if (status === "COMPLETED") completed++;
      else if (status === "FAILED") failed++;
      else if (status === "PENDING") pending++;
    }
  }
  
  var campSheet = ss.getSheetByName("CAMPAIGNS");
  var campData = campSheet.getDataRange().getValues();
  for (var j = 1; j < campData.length; j++) {
    if (campData[j][0] === campaignId) {
      campSheet.getRange(j + 1, 8).setValue(completed);
      campSheet.getRange(j + 1, 9).setValue(failed);
      campSheet.getRange(j + 1, 10).setValue(pending);
      
      if (pending === 0 && (completed + failed) > 0) {
        campSheet.getRange(j + 1, 4).setValue("COMPLETED");
      }
      break;
    }
  }
}

/**
 * Reset campaign execution queue and logs for dry-run testing.
 */
function resetDryRun(campaignId) {
  var ss = getSpreadsheet();
  
  // 1. Reset Call Queue status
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
  
  // 2. Clear Call logs matching campaign
  var logSheet = ss.getSheetByName("CALL_LOG");
  var logData = logSheet.getDataRange().getValues();
  // Clear rows backwards to avoid index shifting problems
  for (var j = logData.length - 1; j >= 1; j--) {
    if (logData[j][1] === campaignId) {
      logSheet.deleteRow(j + 1);
    }
  }
  
  // 3. Reset Campaign status
  var campSheet = ss.getSheetByName("CAMPAIGNS");
  var campData = campSheet.getDataRange().getValues();
  for (var k = 1; k < campData.length; k++) {
    if (campData[k][0] === campaignId) {
      campSheet.getRange(k + 1, 4).setValue("DRAFT");
      campSheet.getRange(k + 1, 6).setValue(""); // Clear approved_at
      campSheet.getRange(k + 1, 8).setValue(0);
      campSheet.getRange(k + 1, 9).setValue(0);
      campSheet.getRange(k + 1, 10).setValue(campData[k][6]); // Restore pending count
      break;
    }
  }
}

// Conditionally expose logic for Node environment testing
function runTestCampaignCreation() {
  createCampaign(
    "TEST-RAKSHA-BANDHAN",
    "TEST - AME Bazaar Raksha Bandhan",
    "Namaste ji, main AME Bazaar ki taraf se bol raha hoon. Aapko aur aapke parivaar ko Raksha Bandhan ki bahut-bahut shubhkamnayein."
  );
}

if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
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
    resetDryRun: resetDryRun
  };
}
