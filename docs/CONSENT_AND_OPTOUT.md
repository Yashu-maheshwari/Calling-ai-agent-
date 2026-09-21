# Consent & Opt-Out Data Layer

**DISCLAIMER: NOT REGULATORY COMPLIANCE**
The fields implemented in the Google Sheets `CUSTOMERS` tab (`consent_status`, `consent_source`, `consent_timestamp`, `opt_out_status`, etc.) are purely **technical routing fields** used by the `Code.js` script to block calls to ineligible customers.

**They DO NOT constitute valid legal or regulatory compliance.**

To conduct legitimate A2P (Application-to-Person) outbound calling in India, AME Bazaar MUST independently satisfy TRAI (Telecom Regulatory Authority of India) and DLT (Distributed Ledger Technology) requirements. This includes:
- **Digital Consent Acquisition (DCA):** Verifiable proof of consent from the customer that is registered with telecom operators.
- **Principal Entity (PE) Registration:** The business must be registered and verified.
- **140-Series Caller ID:** Calls must be routed through approved promotional/transactional telecom headers.

Merely having `consent_status = YES` in a Google Sheet spreadsheet column without verifiable DCA proof behind it does not make a call compliant. The sheet is solely a mechanism to prevent the software from attempting a call when we internally know a customer has opted out or not consented.
