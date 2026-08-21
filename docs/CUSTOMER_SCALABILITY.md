# Customer Database Scalability Audit

This document summarizes the performance characteristics, memory overhead, execution limits, and architectural constraints of the AME Bazaar calling platform database when scaling from 7,000 to 100,000+ customer records.

---

## 1. Local Benchmark Audit Results
The validation and deduplication routines were evaluated locally (V8 engine) using generated datasets to isolate computational limits:

| Scale (Customers) | Record Gen Time | Phone Validation Time | Deduplication Time | Est. Memory Overhead |
| --- | --- | --- | --- | --- |
| **7,000** | 0.013s | 0.019s | 0.002s | < 1 MB |
| **25,000** | 0.033s | 0.031s | 0.001s | 12 MB |
| **50,000** | 0.059s | 0.035s | 0.001s | 17 MB |
| **100,000** | 0.058s | 0.131s | 0.007s | < 1 MB (V8 Garbage Collection) |

---

## 2. Platform Limit Analysis

### A. Google Sheets Limitations
* **Cell Limit**: Google Sheets enforces a hard ceiling of **10,000,000 (10 million) cells** per spreadsheet across all tabs.
* **Volume Projection**: 
  * `CUSTOMERS`: 100,000 rows × 7 columns = 700,000 cells.
  * `CALL_QUEUE`: 3 active campaigns × 100,000 queue rows × 10 columns = 3,000,000 cells.
  * `CALL_LOG`: 3 history runs × 100,000 logs × 7 columns = 2,100,000 cells.
  * **Total**: ~5.8 million cells.
* **Impact**: Google Sheets starts experiencing severe rendering lag and latency above 5,000,000 cells.

### B. Google Apps Script Limitations
* **Execution Timeout**: Standard Google Apps Script executions have a strict timeout limit of **6 minutes (360 seconds)** per run. Workspace accounts permit **30 minutes**.
* **Cell Roundtrip Latency**: Making individual `.setValue()` cell calls on 100,000 rows would trigger thousands of API calls, easily hitting the 6-minute timeout on just 5,000 rows.
* **Solution**: The engine is designed to retrieve values in bulk using a single `sheet.getDataRange().getValues()` call, processing arrays in-memory, and committing updates in chunks.

---

## 3. Operating Range & Batch Sizes

* **Recommended Batch Size**:
  * **Development/Simulations**: `10` to `100` calls.
  * **Production Outbound Runs**: `100` to `500` calls per cron execution loop.
* **Safe Operating Range**: Up to **50,000 master customers** with a rolling history of up to 5 concurrent campaign cycles.

---

## 4. Migration Threshold (Sheets to SQL/BigQuery)
When the active client base surpasses **100,000 customers**, or when total spreadsheet cells exceed **5,000,000**, the master customer database should be migrated out of Google Sheets:
* **Target Migration DB**: Move `CUSTOMERS` and `CALL_LOG` to PostgreSQL (pgvector backend in local Dograh) or Google Cloud SQL / BigQuery.
* **Modular Integration**: Because the calling engine is decoupled via standard APIs, the Google Apps Script connector can easily be replaced by a Node.js/Python script hitting PostgreSQL, leaving the downstream agent business rules completely unchanged.

---

## 5. Operations & Historical Data Preservation

### H. Customer Growth (Adding New Records)
1. Open the `CUSTOMERS` sheet.
2. Append the new customer row to the bottom (assigning a new sequence ID like `C-1002`).
3. Run `validateCustomers()` and `deduplicateCustomers()` to sanitize format and prevent overlapping phone indexes.
4. The customer is immediately available for selection in future campaign cycles.

### I. Campaign History Integrity
* **CALL_LOG Protection**: Call events are logged in an append-only format to `CALL_LOG`. 
* **Call Context Binding**: Each queue row binds `campaign_id + customer_id` together. When the same customer appears in multiple distinct campaigns, they receive unique queue identifiers (e.g. `Q-CAMP-01-1001` and `Q-CAMP-02-1001`), ensuring historical stats remain secure and uncorrupted.
