# Dataset notes

## Curated table — `reefer_telematics_final.csv`

- 50,000 rows × 10 columns; 100 trucks (`RFR-0001` to `RFR-0100`); 2025-01-01 to 2025-03-31.
- Reconstructed `reefer_telematics_final` (the BigQuery table behind the report and dashboard): `SELECT DISTINCT`, `COALESCE(compressor_vibration, 40.0)`, `temp_gap = ROUND(ABS(return_air_temp - set_point_temp), 2)`, then `PARTITION BY DATE(timestamp)` / `CLUSTER BY truck_id`.
- Columns: the nine source columns (`timestamp`, `truck_id`, `ambient_temp`, `set_point_temp`, `return_air_temp`, `compressor_vibration`, `door_open_minutes`, `compressor_run_hours`, `maintenance_required`) plus `temp_gap`.
- Label `maintenance_required`: class 0 = 45,647 rows, class 1 = 4,353 rows. The lab report prints 4,351 for class 1; the CSV has 4,353.
- The raw table had 2,610 NULL `compressor_vibration` values (~5.2%); they are already imputed to 40.0 in this file.

## Course sample — `reefer_telematics_data.csv`

- 5,000 rows × 9 columns; 50 trucks (`RFR-001` to `RFR-050`); 2025-01-01 to 2025-07-28; no missing values.
- Label `reefer_failure_predicted`: 4,457 rows class 0 and 543 rows class 1.
- Simulated IoT telemetry distributed with the IS429 laboratory assignment. A separate sample, not the source of the reported numbers.
