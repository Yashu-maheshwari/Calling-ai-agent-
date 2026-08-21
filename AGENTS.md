# AME Bazaar Calling Agent System Handbook

This handbook details how this calling system works, the configuration of the AME Bazaar agent, how the campaigns are executed, and core rules that must never be broken.

---

## 1. System Topology
The system links Google Sheets (functioning as a dashboard and campaign manager) to a local/remote Dograh setup via a secure API:

`Google Sheets` → `Google Apps Script` → `Dograh outbound API` → `Customer Call` → `Status Callback/Poll` → `Google Sheets`

---

## 2. Dograh Location
* **Docker Port Range**:
  - API: `http://localhost:8000`
  - UI Dashboard: `http://localhost:3010`
* **Local Code Path**: `C:\Users\user\dograh`

---

## 3. AME Bazaar Agent Specification
The primary calling flow is managed by **Workflow ID 1**:
* **Name**: AME Bazaar Customer Festival Greeting & Support
* **Voice**: `Arushi - Hinglish Speaker` (Hinglish/Hindi)
* **Max Call Duration**: Enforced at `60` seconds.

### Crucial Agent Persona Constraints:
1. **Identity**: The agent represents itself solely as `"AME Bazaar"`.
2. **No Placeholders**: Mentions of the default persona `"Sam"` are banned and must never be reintroduced.
3. **No Name Fabrication**: The agent must not claim to have a human name.
4. **Greeting Config**: The start greeting is dynamic and is parsed from the campaign queue via the `{{greeting}}` template parameter.
5. **No Hallucinations**: Information regarding prices, stock levels, business timings, or custom product offers must only originate from verified AME Bazaar knowledge. If not available in context, the agent must politely state that store details can be looked up or sent via WhatsApp.
6. **Graceful Termination**: If the customer wishes to end the call, is busy, or says goodbye, the agent must politely close the interaction.

---

## 4. How Campaigns Work
* The queue is managed inside Google Sheets.
* Google Apps Script processes rows in configured batch sizes.
* Each contact has retry counters, allowing up to `max_attempts` (e.g. 3 retries) with custom interval gaps.
* An **Approval Gate** column forces manual activation of campaigns. No automatic calling must occur without this gate state matching `"APPROVED"`.

---

## 5. Security Rules
* **No Secrets in Repo**: All API keys, database passwords, and provider credentials must reside in environment variables/`.env` files or Google Apps Script Private Script Properties.
* **PII Log Masking**: Do not print complete customer numbers/names in console logs or stdout logs. Use masked strings (e.g., `+91******7890`).

---

## 6. Permanent Zero-Cost & Low-Risk Rules
1. **Zero-Cost-First**: Design for ₹0 software and infrastructure costs. Never purchase, subscribe, or call paid API endpoints without human approval.
2. **Cloudonix Telephony Verification**: Treat Cloudonix outbound routing as paid. Do not execute campaign dialing until pricing/free tier parameters are verified.
3. **Zero-Spend Gate**: Before triggering calling integrations, check the provider billing model, estimate batch cost, and prompt for human approval if > ₹0.
4. **Mandatory Test Progression**: Never bulk dial. Progress incrementally: Local/Browser tests -> 1 Call -> 10 Calls -> 100 Calls (each transition requires explicit manual approval).
5. **Dograh Integrity**: The local working Dograh environment (`C:\Users\user\dograh`) and running Docker volumes must remain untouched.
