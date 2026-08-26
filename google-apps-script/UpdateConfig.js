/**
 * Utility function to securely back up and switch Google Apps Script properties to AWS.
 */
function updateScriptPropertiesForAws() {
  var properties = PropertiesService.getScriptProperties().getProperties();
  Logger.log("=== BACKUP SCRIPT PROPERTIES ===");
  Logger.log(JSON.stringify(properties));
  
  PropertiesService.getScriptProperties().setProperty('DOGRAH_API_ENDPOINT', 'https://voice-api.amebazaar.in');
  Logger.log("=== UPDATE SUCCESSFUL ===");
  Logger.log("DOGRAH_API_ENDPOINT is now set to https://voice-api.amebazaar.in");
  Logger.log("DOGRAH_API_KEY exists: " + (properties['DOGRAH_API_KEY'] ? "YES" : "NO"));
  Logger.log("DOGRAH_WORKFLOW_ID: " + (properties['DOGRAH_WORKFLOW_ID'] || "1"));
}
