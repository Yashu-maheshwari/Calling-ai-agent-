# Google Sheets & Apps Script Setup Guide

This document describes how to set up the campaign dashboard, queue manager, and simulator engine using Google Sheets and Google Apps Script.

---

## Step 1: Create the Google Sheet
1. Open [Google Sheets](https://sheets.google.com).
2. Create a new blank spreadsheet.
3. Rename the spreadsheet to `AME Bazaar Outbound Campaign Dashboard`.

---

## Step 2: Open Google Apps Script
1. Inside your new Google Sheet, click **Extensions** -> **Apps Script** in the top menu.
2. An editor window will open. Rename the script project to `AME Bazaar Calling Campaign Manager`.

---

## Step 3: Insert the Code & Configure Spreadsheet ID
1. Delete any default code in the editor (e.g. `function myFunction() {}`).
2. Copy the entire contents of [`Code.gs`](file:///D:/Projects/Calling-ai-agent-/google-apps-script/Code.gs) from this repository and paste it into the editor.
3. **Configure Spreadsheet ID**:
   * Copy the Spreadsheet ID from the URL of your Google Sheet:
     `https://docs.google.com/spreadsheets/d/[SPREADSHEET_ID]/edit`
   * In `Code.gs` at the top of the file, locate the `SPREADSHEET_ID` variable and replace `"YOUR_SPREADSHEET_ID_HERE"` with your actual Spreadsheet ID:
     ```javascript
     var SPREADSHEET_ID = "YOUR_SPREADSHEET_ID_HERE";
     ```
4. Save the project (click the **Save** floppy icon or press `Ctrl + S`).

---

## Step 4: Run the Sheet Setup
1. In the Apps Script toolbar, select the `setupSheets` function from the dropdown.
2. Click **Run**.
3. **Authorization Requirement**:
   * A prompt will appear asking for permissions. Click **Review Permissions**.
   * Select your Google Account.
   * Under "Advanced", click **Go to AME Bazaar Calling Campaign Manager (unsafe)**.
   * Click **Allow**.
4. Return to your Google Sheet. You will see five tabs created automatically with standard headers: `CUSTOMERS`, `CAMPAIGNS`, `CALL_QUEUE`, `CALL_LOG`, and `SETTINGS`.

---

## Step 5: Load Customers and Validate
1. Go to the `CUSTOMERS` tab.
2. Populate the sheet with your customer data:
   * **customer_id**: unique ID (e.g., `C-101`)
   * **customer_name**: e.g., `Rahul`
   * **phone**: e.g. `9999988888` or `+91 99999-88888`
   * **consent_status**: Set to `YES`
   * **active**: Set to `YES`
3. In the Apps Script editor, run the `validateCustomers` function. This normalizes phone numbers to standard E.164 (`+91XXXXXXXXXX`) format and flags invalid rows or missing consents.
4. Next, run `deduplicateCustomers` to tag duplicate rows without destroying records.

---

## Step 6: Create and Run Campaign
1. Open the Apps Script editor.
2. To simulate creating a campaign:
   * Select and execute `createCampaign` with mock arguments, or customize the initialization values.
   * This creates a Campaign row in the `CAMPAIGNS` tab and populates the `CALL_QUEUE` tab with pending rows.
3. **Human Approval Gate**:
   * Open the `CAMPAIGNS` sheet.
   * The status of the new campaign will be `DRAFT`.
   * To approve execution, run `approveCampaign(campaignId)` via the Apps Script selector or manually edit the status cell in the sheet to `APPROVED`.
4. **Execution Dry-Run**:
   * Run the `runCampaignBatch` function.
   * This will read pending entries from `CALL_QUEUE`, simulate calls instantly (mock durations, random outcomes), append logs to the `CALL_LOG` tab, and update campaign stats dynamically.
   * The process operates fully offline with ₹0 external API costs.

---

## Step 7: Automated CLI Deployment (Optional but Recommended)
Instead of copy-pasting code, you can push changes directly from your terminal using `clasp`:

1. **Enable Apps Script API**:
   * Go to [Google Apps Script Settings](https://script.google.com/home/usersettings).
   * Toggle **Google Apps Script API** to **ON**.
2. **Configure Script ID**:
   * In the Apps Script project editor, click the **Project Settings** (gear icon) on the left sidebar.
   * Copy the **Script ID** (a long alphanumeric string).
   * Open `.clasp.json` in the root of the repository and replace `YOUR_PROJECT_ID` with your actual Script ID:
     ```json
     {
       "scriptId": "paste-your-script-id-here",
       "rootDir": "./google-apps-script"
     }
     ```
3. **Login and Push**:
   * Open a terminal in the root of the project.
   * Run the login command (requires a browser window for Google authentication approval):
     ```bash
     npm run clasp:login
     ```
   * Push the repository's `Code.gs` and `appsscript.json` files directly to Google Drive:
     ```bash
     npm run clasp:push
     ```
