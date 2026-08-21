const fs = require('fs');
const path = require('path');

const file = path.join(__dirname, '../google-apps-script/Code.gs');
let content = fs.readFileSync(file, 'utf8');

if (content.includes('var SPREADSHEET_ID')) {
  console.log('Code.gs is already refactored.');
  process.exit(0);
}

const insertIdx = content.indexOf('var DRY_RUN = true;');
const codeToInsert = `// Configurable Spreadsheet ID for standalone deployments
var SPREADSHEET_ID = "YOUR_SPREADSHEET_ID_HERE";

/**
 * Returns the spreadsheet to operate on.
 * Falls back to active spreadsheet if script is container-bound.
 */
function getSpreadsheet() {
  if (SPREADSHEET_ID && SPREADSHEET_ID !== "YOUR_SPREADSHEET_ID_HERE") {
    return SpreadsheetApp.openById(SPREADSHEET_ID);
  }
  return SpreadsheetApp.getActiveSpreadsheet();
}\n\n`;

content = content.slice(0, insertIdx) + codeToInsert + content.slice(insertIdx);
content = content.replace(/SpreadsheetApp\.getActiveSpreadsheet\(\)/g, 'getSpreadsheet()');

fs.writeFileSync(file, content, 'utf8');
console.log('Modified Code.gs successfully.');
