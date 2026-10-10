# AME Bazaar AI Calling Agent — Owner & Handover Guide

> Last reviewed: 2026-10-10  
> Audience: AME Bazaar owner, future developer, or future AI assistant.  
> Purpose: explain what the project does, how the pieces connect, and how to resume work without rediscovering everything.

## 1. Short answer: can I upload contacts to GAS and let it manage the rest?

**Mostly yes — once the Google Sheet has the expected columns and the campaign is configured.** The intended flow is:

1. Add customer records to the `CUSTOMERS` tab.
2. Keep the consent evidence/source and purpose fields accurate. A billing phone number by itself must not be treated as proof of permission for promotional AI calls.
3. Run validation and duplicate checks.
4. Create a campaign; valid customers are copied into `CALL_QUEUE`.
5. Review the campaign and approve it.
6. When the approved scheduler is enabled, GAS processes the queue gradually, checks call status, records results, and respects the configured limits.
7. Review `CALL_LOG`, `CALL_QUEUE`, and campaign counts.

It is **not** safe to paste phone numbers into an arbitrary blank sheet and expect the system to infer consent, message, or campaign settings. Use the existing schema and evidence-based eligibility.

## 2. System map

```text
Google Sheet
  CUSTOMERS / CAMPAIGNS / CALL_QUEUE / CALL_LOG / SETTINGS
                    |
                    v
Google Apps Script (Code.js)
  validates customers, builds campaigns, controls timing and status
                    |
                    v
DograhTelephonyAdapter (adapters.js)
  sends an API request to Dograh and checks call status/results
                    |
                    v
Dograh workflow / AME Bazaar AI voice agent
                    |
                    v
Configured telephony provider / phone network
                    |
                    v
Customer's phone
```

- **Google Sheets**: operator-facing database and control panel.
- **Google Apps Script (GAS)**: queue manager and campaign controller.
- **Campaign queue engine**: reusable sequential queue logic, also used by automated tests.
- **Dograh**: runs the AI voice conversation.
- **Telephony provider**: connects the AI call to an actual phone. Provider route, account status, and production permission are external dependencies.
- **GitHub**: source code and project memory. A GitHub commit does not itself prove the same code is deployed in the live Apps Script project.

## 3. Important source files

| File | Responsibility |
|---|---|
| `google-apps-script/Code.js` | Google Sheet setup, customer validation, campaigns, pacing, scheduler, status tracking and reset helpers |
| `google-apps-script/campaign_queue.js` | Sequential queue engine used by the project/test harness |
| `google-apps-script/adapters.js` | Provider-neutral adapter contract, mock adapter and Dograh adapter |
| `docs/SAFE_CALL_PACING.md` | Daily cap, gap, hours, scaling and safety policy |
| `docs/DOGRAH_AWS_AND_COST_GUIDE.md` | Deeper Dograh/AWS operational history and cost notes, if present in the repository |

## 4. Google Sheet tabs

### CUSTOMERS
Current V2 schema (keep this exact header order unless code and migration are deliberately changed):

1. `customer_id`
2. `customer_name`
3. `phone`
4. `consent_status`
5. `consent_source`
6. `consent_timestamp`
7. `consent_purpose`
8. `active`
9. `opt_out_status`
10. `opt_out_timestamp`
11. `opt_out_source`
12. `validation_status`
13. `error`

Use one stable customer ID per record. Store a normalized Indian mobile number where possible. Populate consent fields only from real evidence; do not mark `YES` merely because a phone number exists in billing records. Set opt-out fields when a customer says they do not want calls.

### CAMPAIGNS
Stores campaign ID/name, greeting, status, creation/approval time, and customer/completed/failed/pending counts.

### CALL_QUEUE
One row per customer/campaign item. The queue tracks status, attempts, last attempt, next attempt, result and error.

### CALL_LOG
One row per processed call result with timestamp, campaign/customer IDs, status, duration and result/error.

### SETTINGS
Runtime controls, including dry-run state, retry limit, batch size, campaign hours, global daily call limit, random call gap, daily counter and active-call state.

## 5. Key functions in Code.js

| Function | What it does |
|---|---|
| `getSpreadsheet()` | Opens the configured spreadsheet ID |
| `setupSheets()` | Creates/clears the five tabs and writes expected headers/default settings |
| `validateIndianMobile(phone)` | Normalizes a valid Indian mobile to `+91XXXXXXXXXX` or returns null |
| `getCustomersSchemaMap(sheet)` | Detects supported customer schema versions and maps columns |
| `validateCustomers()` | Checks number validity, consent status, active status and opt-out; writes VALID/SKIPPED/INVALID plus an explanation |
| `deduplicateCustomers()` | Marks duplicate valid phone entries as DUPLICATE |
| `createCampaign(campaignId, name, greeting)` | Adds a DRAFT campaign and adds currently VALID customers to CALL_QUEUE |
| `approveCampaign(campaignId)` | Changes campaign status to APPROVED and records approval time |
| `pauseCampaign(campaignId)` | Pauses a campaign |
| `resumeCampaign(campaignId)` | Sets campaign status to RUNNING |
| `runCampaignBatch(campaignId)` | Main queue worker: checks settings and gates, reconciles the prior call, selects eligible work, initiates at most one active phone call globally, and updates tracking state |
| `runScheduledCampaigns()` | Calls the queue worker without a fixed campaign ID; scheduler can choose eligible campaigns |
| `installSafeCampaignScheduler()` | Replaces existing matching triggers with one 5-minute time-driven trigger |
| `stopSafeCampaignScheduler()` | Removes the scheduler triggers created for `runScheduledCampaigns` |
| `getCampaignStatus(campaignId)` | Recounts completed/failed/pending queue rows and updates campaign totals/status |
| `resetDailyPacingCounter()` | Resets the local pacing counter for testing/maintenance; never use to bypass an approved limit |
| `resetDryRun(campaignId)` | Resets a campaign queue/log back to DRAFT for a repeat test; this deletes that campaign's log rows |
| `resetTestCampaignForRetest()`, `runTestCampaignCreation()` | Test helpers; inspect their current implementation before running |

**Critical warning:** `setupSheets()` calls `clear()` on each target tab. Do **not** run it on an existing live spreadsheet unless you intentionally want to erase those tab contents and have a verified backup.

## 6. What the validation gate checks

The current code accepts a record into the VALID set only when:
- the customer schema is supported (V2 has consent and opt-out details);
- the Indian mobile number is valid;
- `consent_status` is `YES` or `TRUE`;
- `opt_out_status` is not YES/TRUE;
- `active` is YES/TRUE.

V1 customer sheets without the V2 opt-out safety fields are blocked from outbound eligibility. Duplicate phone entries are marked DUPLICATE.

**Important:** software can check whether a field says YES; it cannot prove the field is truthful. Keep the consent source, timestamp and purpose tied to genuine evidence and confirm the campaign's permitted classification/route with the telecom provider/TSP before live promotional calling.

## 7. How campaign creation works

Example shape (do not reuse an ID that already exists):

```javascript
createCampaign(
  "SAREE-2026-10-10-A",
  "Saree collection — eligible existing customers",
  "Approved campaign greeting goes here"
);
```

This adds a DRAFT campaign and queues customers currently marked VALID. It does not itself place a phone call. Review the audience and greeting, then approve the campaign when appropriate.

### Queue states and results
- `PENDING`: waiting in queue.
- `COMPLETED`: call result classified as completed.
- `FAILED`: call was attempted but result was not classified as completed.
- Campaign status commonly moves through `DRAFT`, `APPROVED`/`RUNNING`, `PAUSED`, and `COMPLETED`.

Check the actual sheet values and current deployed code before assuming a campaign is ready to run.

## 8. Pacing and scheduler

The documented defaults are:
- global daily cap: 100 calls/day;
- minimum gap: 240 seconds (4 minutes);
- maximum gap: 480 seconds (8 minutes);
- campaign hours: 09:00–20:00;
- one active PSTN call globally;
- scheduler wakes every 5 minutes.

The scheduler waking every five minutes does **not** mean a call happens every five minutes: the worker also checks the randomized gap, active call state, daily cap, campaign status and allowed hours.

The cap is a **local software control**, not a telecom-provider approval or guarantee against blocking. Increasing the cap to 150 or 200 should happen only after reviewing delivery, opt-outs, complaints/failures and the provider/TSP's approved limit. Never use pacing to evade spam controls.

## 9. Dry run versus live calling

In the repository version reviewed on 2026-10-10, `DRY_RUN = true`. When true, the worker selects `MockTelephonyAdapter`, which simulates outcomes and does not initiate a real call through Dograh.

When false, the code reads these Google Apps Script **Script Properties**:
- `DOGRAH_API_ENDPOINT`
- `DOGRAH_API_KEY`
- `DOGRAH_WORKFLOW_ID` (defaults to workflow ID 1 if absent)

Never put the actual API key/token in this document, Sheets, source code, screenshots or GitHub.

The Dograh adapter calls:
- `POST /api/v1/telephony/initiate-call` with `workflow_id` and `phone_number`;
- then checks `GET /api/v1/workflow/{workflow_id}/runs/{run_id}` for status/result.

The adapter expects the initiation response's `message` to contain a run name matching `WR-TEL-OUT-<number>`. If Dograh's response format changes, initiation can fail even if the endpoint is reachable.

The current adapter sends the workflow ID and phone number. It does not send the campaign greeting as part of that API payload. Confirm how the Dograh workflow chooses its prompt/greeting before assuming the Sheet's campaign greeting dynamically changes the voice agent's script.

**Do not switch `DRY_RUN` to false until** the live Apps Script code, Script Properties, provider route/production approval, campaign eligibility and one controlled authorized test call are verified.

## 10. Stop / resume / recovery

- Pause a campaign with `pauseCampaign(campaignId)`.
- Stop scheduled processing with `stopSafeCampaignScheduler()`.
- Resume only after checking the reason for the pause, customer eligibility, call logs, provider status and current limits.
- Do not repeatedly run reset helpers to retry a live campaign without checking the queue/log first; this can remove evidence or reset queue state.
- If a call appears stuck, inspect SETTINGS active-call fields and the Dograh run status before clearing state. Avoid manually clearing active state unless you understand the possible duplicate-call risk.

## 11. What is confirmed versus what still needs verification

Confirmed in the GitHub repository snapshot reviewed on 2026-10-10:
- the code includes customer validation and duplicate detection;
- campaign creation queues valid customers;
- the main worker has a global daily counter, time-window check, randomized gap, active-call lock/state and call result logging;
- `DRY_RUN` is true in the repository source;
- a Dograh adapter and mock adapter exist.

Not proven by a GitHub file alone:
- that the live Apps Script editor/deployment exactly matches this repository snapshot;
- that the live spreadsheet has the expected headers/settings and no stale test rows;
- that the Apps Script Script Properties are correct (never publish their values);
- that a GAS-initiated call has successfully reached a customer;
- that a particular customer list or campaign is legally eligible;
- that a provider/TSP has approved the campaign, traffic volume and number/route.

A prior live-editor test helper may differ from the repository version. Inspect the live Apps Script project and deployment version before relying on repository-only conclusions.

## 12. Recommended handover checklist

Whenever returning to this project after a gap:

1. Read this guide and `docs/SAFE_CALL_PACING.md`.
2. Check the latest GitHub commit and source files.
3. Compare the repository with the live Apps Script editor/deployment; do not assume they match.
4. Check the spreadsheet tabs and settings without running `setupSheets()`.
5. Verify consent evidence, opt-outs, duplicates and campaign purpose.
6. Confirm Dograh health/workflow and telephony provider status.
7. Run a dry-run first and inspect the logs.
8. Only proceed to a controlled live test when route, campaign and customer eligibility are approved.
9. After changes, test, verify, update this guide and commit the documentation/code to GitHub.

## 13. Key project links

- Repository: https://github.com/Yashu-maheshwari/Calling-ai-agent-
- GAS main controller: https://github.com/Yashu-maheshwari/Calling-ai-agent-/blob/main/google-apps-script/Code.js
- Queue engine: https://github.com/Yashu-maheshwari/Calling-ai-agent-/blob/main/google-apps-script/campaign_queue.js
- Telephony adapters: https://github.com/Yashu-maheshwari/Calling-ai-agent-/blob/main/google-apps-script/adapters.js
- Safe pacing policy: https://github.com/Yashu-maheshwari/Calling-ai-agent-/blob/main/docs/SAFE_CALL_PACING.md

---
This guide documents the repository snapshot, not a guarantee that the live GAS deployment has the same code. Update this file whenever the implementation or provider setup changes.
