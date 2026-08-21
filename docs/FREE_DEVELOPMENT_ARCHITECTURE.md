# Free Development Layer: Telephony-Agnostic Architecture

This document describes the design of the telephony-agnostic campaign layer for the AME Bazaar AI Calling platform. The architecture separates campaign state orchestration (Google Sheets / Google Apps Script) from actual telephony execution using a strict adapter interface.

---

## 1. System Components

```mermaid
graph TD
    GS[(Google Sheet)] <--> GAS[Google Apps Script]
    GAS -->|Trigger Call| TA[Telephony Adapter Interface]
    TA -->|Production| CA[SIP/Cloudonix Adapter]
    TA -->|Simulation/Dry-Run| MA[Local Mock Adapter]
    MA -->|Complete 60s Call| GAS
    CA -->|SIP Dialing| D[Dograh API]
```

1. **Google Sheets Dashboard**: Represents the campaign database, containing customer records, campaign schedules, retries, and call status logging.
2. **Google Apps Script Engine**: Contains the scheduler, validation, deduplication rules, and retry policies.
3. **Telephony Adapter Interface**: A standard interface abstracting dialing, hangup, and call results.
4. **Local Mock Adapter**: Simulates a 60-second voice call with customizable results (success, busy, no-answer, voicemail) to enable large-scale dry-runs without actual phone calls or infrastructure costs.

---

## 2. Telephony Adapter Interface
Any telephony provider must implement the following interface:

```javascript
class TelephonyAdapter {
  /**
   * Triggers an outbound call.
   * @param {string} phone - Target phone number.
   * @param {Object} context - Initial context variables (e.g. greeting, customer name).
   * @returns {Promise<string>} Unique run ID representing the call.
   */
  async initiateCall(phone, context) {}

  /**
   * Checks whether the call is completed.
   * @param {string} runId - Unique call session identifier.
   * @returns {Promise<boolean>} Completion state.
   */
  async getCallStatus(runId) {}

  /**
   * Retrieves the outcomes and duration of a completed call.
   * @param {string} runId - Unique call session identifier.
   * @returns {Promise<Object>} Object containing call_duration and call_result.
   */
  async getCallResult(runId) {}

  /**
   * Forcibly terminates an active call.
   * @param {string} runId - Unique call session identifier.
   * @returns {Promise<boolean>} Success state of the hangup.
   */
  async hangupCall(runId) {}
}
```

---

## 3. Dry-Run & Large Scale Simulation
To validate 7,000 customer campaigns without making real calls, the **Mock Telephony Adapter** simulates the call lifecycle:
* Simulates call delays (up to a configured duration limit, defaulting to 60s).
* Returns randomized yet structured outcomes based on a mock distribution (e.g. 70% Completed, 15% No Answer, 10% Busy, 5% Voicemail).
* Updates Apps Script queue status dynamically to prove that the queue engine scales safely and behaves correctly during edge cases (such as handling pause/resume states or retry exhaustion).
