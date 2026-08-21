# Cost and Risk Policy: AME Bazaar AI Calling Platform

This document outlines the mandatory cost constraints, pricing classifications, operational risks, and approval gates required to maintain a **Zero-Cost-First** development footprint and minimize deployment risk.

---

## 1. Zero-Cost-First Principle
All architectural decisions, configurations, and integrations must prioritize ₹0 software and infrastructure costs. No paid service may be consumed, subscribed to, or enabled without explicit human verification and approval.

---

## 2. Component Cost Classifications

| Component | Role | Pricing Classification | Details |
| --- | --- | --- | --- |
| **Docker Desktop / WSL2** | Host environment | **FREE** | Running locally on Windows. |
| **Dograh core stack** | Platform UI & API | **FREE** | Open-source software running locally in Docker. |
| **PostgreSQL (pgvector)** | Database | **FREE** | Open-source relational DB. |
| **Redis** | Task locks / queue | **FREE** | Open-source broker. |
| **MinIO** | Audio recording storage | **FREE** | Open-source S3-compatible storage. |
| **Cloudflared Tunnel** | Webhook networking | **FREE** | Free tunnel tier from Cloudflare. |
| **Google Sheets** | Campaign Queue Dashboard | **FREE** | Cloud spreadsheet storage. |
| **Google Apps Script** | Campaign engine / runner | **FREE** | Google Cloud free quota limits. |
| **AI LLM API** | Prompt reasoning | **POSSIBLY PAID** | Default is local/free provider context. Paid APIs must not be called. |
| **TTS / STT** | Voice generation / audio VAD | **POSSIBLY PAID** | Requires API token mappings. |
| **Cloudonix** | Default outbound SIP | **NOT VERIFIED FREE** | Current default outbound telephony route. Treat as paid until verified. |

> [!CAUTION]
> **Cloudonix** is flagged as **NOT VERIFIED FREE**. Telephony minutes, SIP trunks, and mobile/PSTN routing are generally paid services. Telephony costs must not be assumed to be free.

---

## 3. Operational Risks

1. **Unintended Telephony Bills**: Misconfiguration of SIP routing or provider keys could trigger unexpected usage charges.
2. **Bulk Campaign Overruns**: Launching automation without strict batch limits could exhaust minutes or rate limits quickly.
3. **Carrier / Regulatory Compliance**: Making unsolicited outbound greeting calls can violate regional telemarketing regulations (TRAI DND registry in India).
4. **Volume Overwriting**: Running startup scripts could overwrite persistent database volumes containing historical call records.
5. **Secrets Leakage**: Pushing raw environment files (`.env`) or Sheets credentials to Git.

---

## 4. Zero-Spend Approval Gate
Before any outbound call is executed, the campaign runner must perform the following validation:
1. Verify the selected provider.
2. Estimate the per-call cost and the total campaign cost.
3. Determine remaining free allowances.
4. Display a breakdown of the billing impact.
5. Require manual click/token confirmation (human gate) if the estimated cost is greater than ₹0.

---

## 5. Mandatory Test Progression
The system will enforce a progressive scale-up path:

```mermaid
graph TD
    A["1. Browser/Local Voice Test (Loopback)"] -->|Human Approval| B["2. 1 Real Outbound Test Call"]
    B -->|Human Approval| C["3. 10-Call Campaign Batch"]
    C -->|Human Approval| D["4. 100-Call Campaign Batch"]
    D -->|Human Approval| E["5. Larger Campaign (Verified Compliance)"]
```

* Progressing from one tier to the next is strictly manual and requires explicit human gate confirmation.
* Campaign scripts must abort immediately if any batch run size exceeds the approved gate limit.
