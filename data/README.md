# Dataset notes

- **File:** `reefer_telematics_data.csv` — 5,000 rows, 50 trucks (`RFR-001` to `RFR-050`), 2025-01-01 to 2025-07-28, 9 columns, no missing values.
- **Label:** `reefer_failure_predicted`; 4,457 rows class 0 and 543 rows class 1.
- **Provenance:** simulated IoT telemetry distributed with the IS429 laboratory assignment.
- **Important:** this file is a 5,000-row sample. The BigQuery table described in the report has 50,000 rows and different columns (`maintenance_required`, `compressor_vibration` with 2,610 NULLs); the numbers in the report come from that table, not from this CSV.
