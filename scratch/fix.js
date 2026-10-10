const fs = require('fs');
let code = fs.readFileSync('D:/Projects/Calling-ai-agent-/google-apps-script/Code.js', 'utf8');

const funcStr = 
function performOneClickLiveTest() {
  Logger.log('Starting secure single live test...');
  DRY_RUN = false;
  try {
    isolateSingleTestRow();
    runCampaignBatch('TEST-RAKSHA-BANDHAN');
  } catch (err) {
    Logger.log('Test error: ' + err.message);
  } finally {
    DRY_RUN = true;
    Logger.log('Test finished, DRY_RUN reset to true.');
  }
};

// Remove any existing occurrences
code = code.replace(/function performOneClickLiveTest\(\) \{[\s\S]*?\n\}/g, '');

// Insert it right before the module.exports check
const exportStr = "if (typeof module !== 'undefined' && module.exports) {";
code = code.replace(exportStr, funcStr + "\n\n" + exportStr);

fs.writeFileSync('D:/Projects/Calling-ai-agent-/google-apps-script/Code.js', code.trim() + "\n");
console.log("Done.");
