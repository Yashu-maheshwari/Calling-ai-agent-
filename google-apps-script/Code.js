/**
 * AME Bazaar Outbound Calling Campaign Manager
 * This file is designed for Google Apps Script.
 */

// Node test imports




/**
 * Safe mock-only test function.
 * Real calls are PERMANENTLY DISABLED in this function.
 * Strictly enforces DRY_RUN = true and routes exclusively to MockTelephonyAdapter.
 */
async function performOneClickLiveTest() {
  Logger.log('Starting safe mock-only single test (real calls permanently disabled)...');
  // Safety Invariant 1: DRY_RUN must remain true. Under no circumstances may this function disable DRY_RUN.
  DRY_RUN = true;
  if (typeof global !== 'undefined') global.DRY_RUN = true;
  try {
    if (typeof isolateSingleTestRow === 'function') {
      isolateSingleTestRow();
    }
    // Safety Invariant 2: Explicit mock adapter injection.
    // Even if DRY_RUN were accidentally manipulated to false, passing MockTelephonyAdapter
    // guarantees that real DograhTelephonyAdapter is never constructed or dialed.
    var mockAdapter = new MockTelephonyAdapter();
    return await runCampaignBatch('TEST-RAKSHA-BANDHAN', mockAdapter);
  } catch (err) {
    Logger.log('Mock test error: ' + err.message);
    return { status: 'ERROR', error: err.message };
  } finally {
    DRY_RUN = true;
    if (typeof global !== 'undefined') global.DRY_RUN = true;
    Logger.log('Mock test finished. DRY_RUN is enforced true.');
  }
}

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
if (typeof global !== 'undefined') global.DRY_RUN = DRY_RUN;

function setupSheets() {
  var ss = getSpreadsheet();
  var sheets = {
    "CUSTOMERS": ["customer_id", "customer_name", "phone", "consent_status", "consent_source", "consent_timestamp", "consent_purpose", "active", "opt_out_status", "opt_out_timestamp", "opt_out_source", "validation_status", "error"],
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
  settingsSheet.appendRow(["batch_size", "1"]);
  settingsSheet.appendRow(["gap_seconds", "240"]);
  settingsSheet.appendRow(["start_time", "09:00"]);
  settingsSheet.appendRow(["end_time", "20:00"]);
  // Compliance-first pacing controls. Global across ALL campaigns.
  settingsSheet.appendRow(["daily_call_limit", "100"]);
  settingsSheet.appendRow(["min_gap_seconds", "240"]);
  settingsSheet.appendRow(["max_gap_seconds", "480"]);
  settingsSheet.appendRow(["daily_calls", "0"]);
  settingsSheet.appendRow(["daily_call_date", ""]);
  settingsSheet.appendRow(["next_call_after", ""]);
  settingsSheet.appendRow(["active_run_id", ""]);
  settingsSheet.appendRow(["active_campaign_id", ""]);
  settingsSheet.appendRow(["active_customer_id", ""]);
  settingsSheet.appendRow(["active_queue_id", ""]);
  settingsSheet.appendRow(["last_scheduled_campaign_id", ""]);
}

function validateIndianMobile(phone) {
  if (!phone) return null;
  var clean = String(phone).replace(/[\s\-\(\)]/g, '');
  if (clean.substring(0, 3) === "+91") clean = clean.substring(3);
  else if (clean.substring(0, 2) === "91") clean = clean.substring(2);
  else if (clean.charAt(0) === "0") clean = clean.substring(1);
  return /^[6-9]\d{9}$/.test(clean) ? "+91" + clean : null;
}

function getCustomersSchemaMap(sheet) {
  if (!sheet) return null;
  var data = sheet.getDataRange().getValues();
  if (!data || data.length === 0) return null;
  var headers = data[0].map(function(h) { return String(h).trim(); });
  if (headers.length < 7) return null;
  var expectedV1 = ["customer_id", "customer_name", "phone", "consent_status", "active", "validation_status", "error"];
  var expectedV2 = ["customer_id", "customer_name", "phone", "consent_status", "consent_source", "consent_timestamp", "consent_purpose", "active", "opt_out_status", "opt_out_timestamp", "opt_out_source", "validation_status", "error"];
  
  var isV1 = headers.length === expectedV1.length && headers.every(function(val, index) { return val === expectedV1[index]; });
  var isV2 = headers.length === expectedV2.length && headers.every(function(val, index) { return val === expectedV2[index]; });
  
  if (!isV1 && !isV2) return null;
  
  var map = {};
  for (var i = 0; i < headers.length; i++) map[headers[i]] = i;
  return { version: isV1 ? 1 : 2, map: map, length: headers.length };
}

function validateCustomers() {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CUSTOMERS");
  if (!sheet) return;
  var schema = getCustomersSchemaMap(sheet);
  if (!schema) throw new Error("Failsafe: Malformed CUSTOMERS schema detected. Halting validation.");
  var map = schema.map;
  var colVal = map["validation_status"] + 1;
  var colErr = map["error"] + 1;
  var colPhone = map["phone"] + 1;
  
  var data = sheet.getDataRange().getValues();
  for (var i = 1; i < data.length; i++) {
    var phone = data[i][map["phone"]];
    var consent = String(data[i][map["consent_status"]] || '').toUpperCase();
    var active = String(data[i][map["active"]] || '').toUpperCase();
    var optOut = schema.version === 2 ? String(data[i][map["opt_out_status"]] || '').toUpperCase() : "UNKNOWN";
    var normalizedPhone = validateIndianMobile(phone);
    if (schema.version === 1) {
      sheet.getRange(i + 1, colVal).setValue("SKIPPED");
      sheet.getRange(i + 1, colErr).setValue("Outbound blocked: opt-out safety fields unavailable in V1 schema.");
    } else if (!normalizedPhone) {
      sheet.getRange(i + 1, colVal).setValue("INVALID");
      sheet.getRange(i + 1, colErr).setValue("Invalid Indian mobile number format");
    } else if (consent !== "YES" && consent !== "TRUE") {
      sheet.getRange(i + 1, colVal).setValue("SKIPPED");
      sheet.getRange(i + 1, colErr).setValue("No customer consent");
    } else if (optOut === "YES" || optOut === "TRUE") {
      sheet.getRange(i + 1, colVal).setValue("SKIPPED");
      sheet.getRange(i + 1, colErr).setValue("Customer opted out");
    } else if (active !== "YES" && active !== "TRUE") {
      sheet.getRange(i + 1, colVal).setValue("SKIPPED");
      sheet.getRange(i + 1, colErr).setValue("Customer is inactive");
    } else {
      sheet.getRange(i + 1, colVal).setValue("VALID");
      sheet.getRange(i + 1, colErr).setValue("");
      sheet.getRange(i + 1, colPhone).setValue(normalizedPhone);
    }
  }
}

function deduplicateCustomers() {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("CUSTOMERS");
  if (!sheet) return;
  var schema = getCustomersSchemaMap(sheet);
  if (!schema) throw new Error("Failsafe: Malformed CUSTOMERS schema detected. Halting deduplication.");
  var map = schema.map;
  var data = sheet.getDataRange().getValues();
  var seen = {};
  for (var i = 1; i < data.length; i++) {
    var phone = data[i][map["phone"]];
    var status = data[i][map["validation_status"]];
    if (status !== "VALID") continue;
    if (seen[phone]) {
      sheet.getRange(i + 1, map["validation_status"] + 1).setValue("DUPLICATE");
      sheet.getRange(i + 1, map["error"] + 1).setValue("Duplicate customer entry based on phone");
    } else seen[phone] = true;
  }
}

function createCampaign(campaignId, name, greeting) {
  var ss = getSpreadsheet();
  var compSheet = ss.getSheetByName("CAMPAIGNS");
  compSheet.appendRow([campaignId, name, greeting, "DRAFT", new Date().toISOString(), "", 0, 0, 0, 0]);
  var custSheet = ss.getSheetByName("CUSTOMERS");
  var schema = getCustomersSchemaMap(custSheet);
  if (!schema) throw new Error("Failsafe: Malformed CUSTOMERS schema detected. Cannot create campaign.");
  var map = schema.map;
  var queueSheet = ss.getSheetByName("CALL_QUEUE");
  var custData = custSheet.getDataRange().getValues();
  var total = 0;
  for (var i = 1; i < custData.length; i++) {
    if (custData[i][map["validation_status"]] === "VALID") {
      queueSheet.appendRow(["Q-" + campaignId + "-" + custData[i][map["customer_id"]], campaignId, custData[i][map["customer_id"]], custData[i][map["phone"]], "PENDING", 0, "", "", "", ""]);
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
async function runCampaignBatch(campaignId, adapterOverride) {
  // Compliance-first execution model:
  // - GLOBAL daily cap across all campaigns.
  // - ONE active PSTN call at a time.
  // - Randomized gap between call initiations.
  // - Approved campaign hours only.
  // - Existing consent/opt-out gates remain mandatory.
  // This pacing reduces burst traffic; it does NOT make an otherwise non-compliant
  // campaign compliant or guarantee that a carrier will not classify/report spam.

  var lock;
  if (typeof LockService !== 'undefined') {
    lock = LockService.getScriptLock();
    try {
      var hasLock = lock.tryLock(10000);
      if (!hasLock) return { status: "LOCKED", processed: 0 };
    } catch (e) {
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

    function settingNumber(key, fallback) {
      var n = Number(settings[key]);
      return isFinite(n) && n >= 0 ? n : fallback;
    }

    function settingText(key, fallback) {
      var v = String(settings[key] === undefined || settings[key] === null ? '' : settings[key]).trim();
      return v || fallback;
    }

    function setSetting(key, value) {
      var data = settingsSheet.getDataRange().getValues();
      for (var x = 1; x < data.length; x++) {
        if (String(data[x][0]).trim().toLowerCase() === key.toLowerCase()) {
          settingsSheet.getRange(x + 1, 2).setValue(String(value));
          settings[key.toLowerCase()] = String(value);
          return;
        }
      }
      settingsSheet.appendRow([key, String(value)]);
      settings[key.toLowerCase()] = String(value);
    }

    function parseTimeToMinutes(value, fallback) {
      var parts = String(value || '').split(':');
      if (parts.length !== 2) return fallback;
      var h = Number(parts[0]), m = Number(parts[1]);
      if (!isFinite(h) || !isFinite(m) || h < 0 || h > 23 || m < 0 || m > 59) return fallback;
      return h * 60 + m;
    }

    function currentMinuteOfDay(date) {
      return date.getHours() * 60 + date.getMinutes();
    }

    function isWithinHours(date) {
      var startMin = parseTimeToMinutes(settingText("start_time", "09:00"), 540);
      var endMin = parseTimeToMinutes(settingText("end_time", "20:00"), 1200);
      var nowMin = currentMinuteOfDay(date);
      return nowMin >= startMin && nowMin <= endMin;
    }

    function todayKey(date) {
      return Utilities.formatDate(date, Session.getScriptTimeZone() || "Asia/Kolkata", "yyyy-MM-dd");
    }

    function refreshDailyCounter(now) {
      var today = todayKey(now);
      var savedDate = settingText("daily_call_date", "");
      if (savedDate !== today) {
        setSetting("daily_call_date", today);
        setSetting("daily_calls", "0");
        return 0;
      }
      return Math.max(0, Math.floor(settingNumber("daily_calls", 0)));
    }

    function randomGapSeconds() {
      var minGap = Math.max(60, Math.floor(settingNumber("min_gap_seconds", 240)));
      var maxGap = Math.max(minGap, Math.floor(settingNumber("max_gap_seconds", 480)));
      return minGap + Math.floor(Math.random() * (maxGap - minGap + 1));
    }

    function clearActiveCallState() {
      setSetting("active_run_id", "");
      setSetting("active_campaign_id", "");
      setSetting("active_customer_id", "");
      setSetting("active_queue_id", "");
    }

    function buildAdapter() {
      if (adapterOverride) return adapterOverride;
      if (DRY_RUN === true) return new MockTelephonyAdapter();
      // Hard interlock: Test campaigns are strictly forbidden from real telephony adapters.
      if (campaignId === 'TEST-RAKSHA-BANDHAN') {
        throw new Error('CRITICAL SAFETY BLOCK: TEST-RAKSHA-BANDHAN is strictly mock-only. Real telephony adapter blocked.');
      }
      var apiEndpoint = readScriptProperty('DOGRAH_API_ENDPOINT');
      var apiKey = readScriptProperty('DOGRAH_API_KEY');
      var workflowId = Number(readScriptProperty('DOGRAH_WORKFLOW_ID') || 1);
      if (!apiEndpoint || !apiKey) throw new Error('Dograh API endpoint/key are not configured in Script Properties');
      return new DograhTelephonyAdapter({ apiEndpoint: apiEndpoint, apiKey: apiKey, workflowId: workflowId });
    }

    function findQueueRow(queueData, queueId, customerId, campaignId) {
      for (var q = 1; q < queueData.length; q++) {
        if (queueId && String(queueData[q][0]) === String(queueId)) return q + 1;
        if (String(queueData[q][1]) === String(campaignId) &&
            String(queueData[q][2]) === String(customerId)) return q + 1;
      }
      return -1;
    }

    function markOptOutIfNeeded(customerId, campaignId, result, error) {
      var resultStr = String(result || "").toLowerCase();
      var errorStr = String(error || "").toLowerCase();
      if (!resultStr.match(/(opt_out|opt-out|dnd|do not call|stop calling|remove my number|no more calls)/) &&
          !errorStr.match(/(opt_out|opt-out|dnd|do not call|stop calling|remove my number|no more calls)/)) return;

      var custSheet = ss.getSheetByName("CUSTOMERS");
      var schema = getCustomersSchemaMap(custSheet);
      if (!schema) return;
      var custData = custSheet.getDataRange().getValues();
      var map = schema.map;
      for (var c = 1; c < custData.length; c++) {
        if (String(custData[c][map["customer_id"]]) === String(customerId)) {
          if (schema.version === 2) {
            custSheet.getRange(c + 1, map["opt_out_status"] + 1).setValue("YES");
            custSheet.getRange(c + 1, map["opt_out_timestamp"] + 1).setValue(new Date().toISOString());
            custSheet.getRange(c + 1, map["opt_out_source"] + 1).setValue("Campaign: " + campaignId);
          }
          custSheet.getRange(c + 1, map["validation_status"] + 1).setValue("SKIPPED");
          custSheet.getRange(c + 1, map["error"] + 1).setValue("Customer opted out during call");
          return;
        }
      }
    }

    async function finalizeActiveCall(adapter) {
      var activeRunId = settingText("active_run_id", "");
      if (!activeRunId) return { active: false, completed: false };

      var activeCampaignId = settingText("active_campaign_id", "");
      var activeCustomerId = settingText("active_customer_id", "");
      var activeQueueId = settingText("active_queue_id", "");
      if (!activeCampaignId || !activeCustomerId || !activeQueueId) {
        clearActiveCallState();
        return { active: false, completed: false, error: "Incomplete active-call state cleared" };
      }

      var done = false;
      try {
        done = await adapter.getCallStatus(activeRunId);
      } catch (e) {
        return { active: true, completed: false, error: "Active call status check failed: " + e.message };
      }

      if (!done) return { active: true, completed: false };

      var result = await adapter.getCallResult(activeRunId);
      var queueSheet = ss.getSheetByName("CALL_QUEUE");
      var logSheet = ss.getSheetByName("CALL_LOG");
      var queueData = queueSheet.getDataRange().getValues();
      var row = findQueueRow(queueData, activeQueueId, activeCustomerId, activeCampaignId);

      var finalStatus = String(result.call_result || "").toLowerCase() === "completed" ? "COMPLETED" : "FAILED";
      var finalError = finalStatus === "FAILED" ? "Call failed with disposition: " + String(result.call_result || "unknown") : "";

      if (row > 0) {
        queueSheet.getRange(row, 5).setValue(finalStatus);
        queueSheet.getRange(row, 7).setValue(new Date().toISOString());
        queueSheet.getRange(row, 9).setValue(result.call_result || "error");
        queueSheet.getRange(row, 10).setValue(finalError);
      }

      logSheet.appendRow([
        new Date().toISOString(), activeCampaignId, activeCustomerId,
        finalStatus === "COMPLETED" ? "SUCCESS" : "FAILED",
        result.call_duration || 0, result.call_result || "error", finalError
      ]);

      markOptOutIfNeeded(activeCustomerId, activeCampaignId, result.call_result, finalError);
      clearActiveCallState();
      getCampaignStatus(activeCampaignId);
      return { active: false, completed: true, campaignId: activeCampaignId, customerId: activeCustomerId };
    }

    var now = new Date();
    var dailyLimit = Math.max(1, Math.floor(settingNumber("daily_call_limit", 100)));
    var dailyCalls = refreshDailyCounter(now);

    // Always reconcile the previous call first. This guarantees max ONE active call globally.
    var adapter = buildAdapter();
    var reconciliation = await finalizeActiveCall(adapter);
    if (reconciliation.active) {
      return { status: "ACTIVE_CALL", message: "Previous call is still running; no new call started.", processed: 0 };
    }

    now = new Date();
    dailyCalls = refreshDailyCounter(now);

    if (dailyCalls >= dailyLimit) {
      return { status: "DAILY_LIMIT", dailyCalls: dailyCalls, dailyLimit: dailyLimit, processed: 0 };
    }

    var nextCallAfterText = settingText("next_call_after", "");
    if (nextCallAfterText) {
      var nextCallAfter = new Date(nextCallAfterText);
      if (!isNaN(nextCallAfter.getTime()) && now.getTime() < nextCallAfter.getTime()) {
        return { status: "WAITING_GAP", next_call_after: nextCallAfter.toISOString(), dailyCalls: dailyCalls, processed: 0 };
      }
    }

    if (!isWithinHours(now)) {
      return { status: "OUTSIDE_HOURS", processed: 0 };
    }

    var campSheet = ss.getSheetByName("CAMPAIGNS");
    var campData = campSheet.getDataRange().getValues();
    campaignId = campaignId || settingText("active_campaign_id", "");
    
    // If no campaign was explicitly requested, use round-robin among APPROVED/RUNNING campaigns.
    if (!campaignId) {
      var activeIds = [];
      for (var a = 1; a < campData.length; a++) {
        var st = String(campData[a][3] || "").trim().toUpperCase();
        if (st === "APPROVED" || st === "RUNNING") activeIds.push(String(campData[a][0]));
      }
      if (activeIds.length === 0) return { status: "NO_ACTIVE_CAMPAIGN", processed: 0 };

      var lastCampaign = settingText("last_scheduled_campaign_id", "");
      var idx = activeIds.indexOf(lastCampaign);
      campaignId = activeIds[(idx + 1) % activeIds.length];
    }

    var isApproved = false;
    var greeting = "";
    for (var j = 1; j < campData.length; j++) {
      if (String(campData[j][0]) === String(campaignId)) {
        var normStatus = String(campData[j][3]).trim().toUpperCase();
        if (normStatus === "APPROVED" || normStatus === "RUNNING") {
          isApproved = true;
          greeting = campData[j][2];
          campSheet.getRange(j + 1, 4).setValue("RUNNING");
        }
        break;
      }
    }
    if (!isApproved) return { status: "PAUSED", processed: 0 };

    var maxAttempts = Math.max(1, Math.floor(settingNumber("max_attempts", 3)));
    var queueSheet = ss.getSheetByName("CALL_QUEUE");
    var queueData = queueSheet.getDataRange().getValues();
    var selected = null;

    for (var q = 1; q < queueData.length; q++) {
      var qCamp = String(queueData[q][1]).trim();
      var qStatus = String(queueData[q][4]).trim().toUpperCase();
      var qAttempts = Number(queueData[q][5] || 0);
      if (qCamp !== String(campaignId).trim()) continue;
      if (qStatus !== "PENDING" && !(qStatus === "FAILED" && qAttempts < maxAttempts)) continue;
      selected = {
        queueId: queueData[q][0],
        customerId: queueData[q][2],
        phone: queueData[q][3],
        rowIndex: q + 1,
        attempts: qAttempts
      };
      break;
    }

    if (!selected) {
      getCampaignStatus(campaignId);
      return { status: "CAMPAIGN_EMPTY", campaignId: campaignId, processed: 0 };
    }

    // Reserve the queue row BEFORE the network call.
    selected.attempts += 1;
    queueSheet.getRange(selected.rowIndex, 5).setValue("RUNNING");
    queueSheet.getRange(selected.rowIndex, 6).setValue(selected.attempts);
    queueSheet.getRange(selected.rowIndex, 7).setValue(now.toISOString());

    var runId;
    try {
      runId = await adapter.initiateCall(selected.phone, {
        customer_name: "Customer " + selected.customerId,
        greeting: greeting
      });
    } catch (err) {
      queueSheet.getRange(selected.rowIndex, 5).setValue("FAILED");
      queueSheet.getRange(selected.rowIndex, 9).setValue("error");
      queueSheet.getRange(selected.rowIndex, 10).setValue(err.message);
      queueSheet.getRange(selected.rowIndex, 7).setValue(new Date().toISOString());

      ss.getSheetByName("CALL_LOG").appendRow([
        new Date().toISOString(), campaignId, selected.customerId,
        "FAILED", 0, "error", err.message
      ]);

      setSetting("daily_calls", String(dailyCalls + 1));
      setSetting("next_call_after", new Date(Date.now() + randomGapSeconds() * 1000).toISOString());
      setSetting("last_scheduled_campaign_id", String(campaignId));
      return { status: "INITIATION_FAILED", campaignId: campaignId, customerId: selected.customerId, processed: 1 };
    }

    // Count the attempt immediately. If the script crashes after initiation, we must not duplicate the call.
    var gapSeconds = randomGapSeconds();
    setSetting("daily_calls", String(dailyCalls + 1));
    setSetting("next_call_after", new Date(Date.now() + gapSeconds * 1000).toISOString());
    setSetting("active_run_id", runId);
    setSetting("active_campaign_id", String(campaignId));
    setSetting("active_customer_id", String(selected.customerId));
    setSetting("active_queue_id", String(selected.queueId));
    setSetting("last_scheduled_campaign_id", String(campaignId));

    return {
      status: "INITIATED",
      campaignId: campaignId,
      customerId: selected.customerId,
      runId: runId,
      dailyCalls: dailyCalls + 1,
      dailyLimit: dailyLimit,
      next_call_after: new Date(Date.now() + gapSeconds * 1000).toISOString(),
      processed: 1
    };
  } finally {
    if (lock && typeof LockService !== 'undefined') lock.releaseLock();
  }
}

/**
 * Scheduler entry point. It is intentionally global: multiple campaigns share
 * the same daily cap, gap and single-active-call safety gate.
 */
function runScheduledCampaigns() {
  return runCampaignBatch("");
}

/**
 * Creates exactly one 5-minute time-driven scheduler trigger.
 * The trigger only wakes the queue; pacing and daily caps are enforced in code.
 */
function installSafeCampaignScheduler() {
  if (typeof ScriptApp === 'undefined') throw new Error("ScriptApp unavailable");
  var triggers = ScriptApp.getProjectTriggers();
  for (var i = 0; i < triggers.length; i++) {
    if (triggers[i].getHandlerFunction() === "runScheduledCampaigns") {
      ScriptApp.deleteTrigger(triggers[i]);
    }
  }
  ScriptApp.newTrigger("runScheduledCampaigns").timeBased().everyMinutes(5).create();
  return "Safe scheduler installed: every 5 minutes, one active call max, global daily cap enforced.";
}

function stopSafeCampaignScheduler() {
  if (typeof ScriptApp === 'undefined') throw new Error("ScriptApp unavailable");
  var removed = 0;
  var triggers = ScriptApp.getProjectTriggers();
  for (var i = 0; i < triggers.length; i++) {
    if (triggers[i].getHandlerFunction() === "runScheduledCampaigns") {
      ScriptApp.deleteTrigger(triggers[i]);
      removed++;
    }
  }
  return "Safe scheduler stopped. Removed triggers: " + removed;
}

function resetDailyPacingCounter() {
  var ss = getSpreadsheet();
  var settingsSheet = ss.getSheetByName("SETTINGS");
  var data = settingsSheet.getDataRange().getValues();
  var today = Utilities.formatDate(new Date(), Session.getScriptTimeZone() || "Asia/Kolkata", "yyyy-MM-dd");
  for (var i = 1; i < data.length; i++) {
    var key = String(data[i][0]).trim().toLowerCase();
    if (key === "daily_call_date") settingsSheet.getRange(i + 1, 2).setValue(today);
    if (key === "daily_calls") settingsSheet.getRange(i + 1, 2).setValue("0");
    if (key === "next_call_after") settingsSheet.getRange(i + 1, 2).setValue("");
  }
  return "Daily pacing counter reset for " + today;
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
  createCampaign("TEST-RAKSHA-BANDHAN", "TEST - AME Bazaar Saree Festive", "Namaste ji, main AME Bazaar, Kirari se bol raha/rahi hoon. Hum aapko hamari nayi saree collection aur tyoharon ke offers ke baare mein batane ke liye call kar rahe hain.");
}



if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    get DRY_RUN() { return DRY_RUN; },
    set DRY_RUN(val) {
      DRY_RUN = val;
      if (typeof global !== 'undefined') global.DRY_RUN = val;
    },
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
    readScriptProperty: readScriptProperty,
    getCustomersSchemaMap: getCustomersSchemaMap,
    runScheduledCampaigns: runScheduledCampaigns,
    installSafeCampaignScheduler: installSafeCampaignScheduler,
    stopSafeCampaignScheduler: stopSafeCampaignScheduler,
    resetDailyPacingCounter: resetDailyPacingCounter,
    performOneClickLiveTest: performOneClickLiveTest
  };
}
