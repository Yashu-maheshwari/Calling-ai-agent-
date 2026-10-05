# Safe Call Pacing Policy

## Purpose

The campaign engine is designed to avoid sudden outbound call bursts. This is a technical safety control, not a way to bypass telecom spam/UCC detection or regulatory requirements.

## Default production-safe settings

- daily_call_limit = 100
- min_gap_seconds = 240 (4 minutes)
- max_gap_seconds = 480 (8 minutes)
- batch_size = 1
- campaign hours: 09:00–20:00
- maximum active PSTN calls: 1 globally
- daily limit is shared across all campaigns

The scheduler wakes every 5 minutes. The code itself decides whether a call is allowed. If the randomized gap has not elapsed, no call is started.

## Scaling plan

Do not increase volume merely because the code can handle it.

Suggested operational stages:

1. Start at 100/day.
2. Review provider/TSP delivery, complaints, opt-outs, failed/abandoned calls and campaign classification.
3. If the approved provider route remains compliant and healthy, change the global daily cap to 150.
4. Repeat review before moving to 200.
5. Continue only after provider/TSP approval and operational evidence support the higher rate.

Changing daily_call_limit alone does not change the telecom provider's permitted traffic limits.

## Two campaigns

Multiple campaigns may exist at the same time, but the scheduler uses one global queue gate:

Campaign A -> Campaign B -> Campaign A -> ...

Only one call can be active at a time. Both campaigns share the same daily call cap, pacing gap, campaign-hours window and global active-call lock.

## Customer upload

Uploading 6,000 customers does not initiate 6,000 calls.

Customers are placed into CALL_QUEUE. The scheduler consumes the queue gradually according to the global limits.

## Safety gates that remain mandatory

Calls are blocked for:

- invalid Indian mobile numbers
- missing consent
- inactive customers
- recorded opt-outs
- duplicate phone records
- campaigns that are not APPROVED/RUNNING

An opt-out detected during a call is recorded back into CUSTOMERS and prevents future eligibility.

## Important telecom limitation

TRAI treats unwanted voice calls as UCC/spam and commercial communication must use the appropriate registered route/headers and customer consent/preferences as applicable. A slower call rate does not make an otherwise non-compliant campaign compliant.

Before enabling live calling, AME Bazaar must confirm the exact campaign classification, sender registration/DLT requirements, number series/voice header and provider/TSP approval for the script and recipient list.

## Scheduler

Run installSafeCampaignScheduler() once after the project is deployed and approved for live use.

To stop automatic calling:

stopSafeCampaignScheduler()

To reset the local daily counter for testing:

resetDailyPacingCounter()

Do not use the reset function to exceed a provider/TSP or regulatory daily limit.

## Current implementation

- google-apps-script/Code.js contains the global daily cap, one-active-call gate, randomized gap, round-robin campaign selection and scheduler.
- google-apps-script/campaign_queue.js is also sequential by default and no longer launches a batch of calls concurrently.
