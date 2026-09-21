/**
 * Utility function to securely back up metadata and switch Google Apps Script properties to AWS.
 */
function updateScriptPropertiesForAws() {
  var properties = PropertiesService.getScriptProperties().getProperties();
  
  // Safe metadata logging (excluding raw secret values)
  Logger.log("=== SAFE METADATA BACKUP ===");
  for (var key in properties) {
    if (key === 'DOGRAH_API_KEY') {
      Logger.log(key + " exists: YES (value masked)");
    } else {
      Logger.log(key + ": " + properties[key]);
    }
  }
  
  // Update endpoint only
  PropertiesService.getScriptProperties().setProperty('DOGRAH_API_ENDPOINT', 'https://voice-api.amebazaar.in');
  
  Logger.log("=== UPDATE SUCCESSFUL ===");
  var updatedProps = PropertiesService.getScriptProperties().getProperties();
  Logger.log("DOGRAH_API_ENDPOINT: " + updatedProps['DOGRAH_API_ENDPOINT']);
  Logger.log("DOGRAH_API_KEY exists: " + (updatedProps['DOGRAH_API_KEY'] ? "YES" : "NO"));
  Logger.log("DOGRAH_WORKFLOW_ID: " + (updatedProps['DOGRAH_WORKFLOW_ID'] || "1"));
}

/**
 * Performs a safe integration check to confirm Google Apps Script can communicate with the AWS API.
 */
function testAwsConnection() {
  var apiEndpoint = PropertiesService.getScriptProperties().getProperty('DOGRAH_API_ENDPOINT') || 'https://voice-api.amebazaar.in';
  var apiKey = PropertiesService.getScriptProperties().getProperty('DOGRAH_API_KEY');
  
  var url = apiEndpoint + '/api/v1/health';
  Logger.log("Testing connection to: " + url);
  
  try {
    var response = UrlFetchApp.fetch(url, {
      method: 'get',
      muteHttpExceptions: true
    });
    
    var code = response.getResponseCode();
    var text = response.getContentText();
    Logger.log("HTTP Code: " + code);
    Logger.log("Response: " + text);
    
    if (code === 200) {
      Logger.log("Connection successful!");
    } else {
      Logger.log("Connection failed with code: " + code);
    }
  } catch (err) {
    Logger.log("Error fetching API: " + err.message);
  }
}

/**
 * Safe sheet helper to isolate exactly C-001 as PENDING and set C-002 through C-010 to PAUSED.
 */
function isolateSingleTestRow() {
  var ss = getSpreadsheet();
  var queueSheet = ss.getSheetByName("CALL_QUEUE");
  var queueData = queueSheet.getDataRange().getValues();
  var count = 0;
  for (var i = 1; i < queueData.length; i++) {
    if (queueData[i][1] === "TEST-RAKSHA-BANDHAN") {
      var custId = queueData[i][2];
      if (custId === "C-001") {
        queueSheet.getRange(i + 1, 5).setValue("PENDING");
        queueSheet.getRange(i + 1, 6).setValue(0);
      } else {
        queueSheet.getRange(i + 1, 5).setValue("PAUSED");
      }
      count++;
    }
  }
  Logger.log("Processed " + count + " rows. Isolated C-001 as PENDING and set rest to PAUSED.");
  if (typeof SpreadsheetApp !== 'undefined') SpreadsheetApp.flush();
}

function inspectSettingsSheet() {
  var ss = getSpreadsheet();
  var sheet = ss.getSheetByName("SETTINGS");
  var data = sheet.getDataRange().getValues();
  Logger.log("=== SETTINGS SHEET DUMP ===");
  for (var i = 0; i < data.length; i++) {
    Logger.log("Row " + (i + 1) + ": Key=[" + data[i][0] + "] (type=" + typeof data[i][0] + "), Value=[" + data[i][1] + "] (type=" + typeof data[i][1] + ")");
  }
}
