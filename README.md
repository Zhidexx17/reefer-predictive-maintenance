# Reefer Predictive Maintenance

Predicting cooling-system (reefer) failures in a cold-chain fleet with BigQuery SQL, BigQuery ML, and Looker Studio.

`IS429 Big Data Analytics` · class C / lab CL · semester 3, odd semester 2025/2026 · individual final exam · Rafly Ahmad Julyana · BigQuery · BigQuery ML · Looker Studio

## Overview

The project analyzes simulated IoT telemetry from the cold-chain fleet of PT TransABC Logistik (fictional, Transportation sector) to flag reefers due for maintenance. It covers profiling, cleaning, feature engineering, EDA, table curation, a logistic-regression model with global attribution, and a Looker Studio dashboard that is no longer live because its BigQuery source table no longer exists (see Limitations).

## Data

Both sources share nine fields: `timestamp`, `truck_id`, `ambient_temp`, `set_point_temp`, `return_air_temp`, `compressor_vibration`, `door_open_minutes`, `compressor_run_hours`, and a maintenance label. The telemetry is simulated and distributed with the course assignment.

| Source | Size | Label | Notes |
|---|---|---|---|
| BigQuery `reefer_telematics` | 50,000 rows × 9 columns | `maintenance_required` | `compressor_vibration` has 2,610 NULLs (~5.2%); Normal 45,647 vs Failure 4,351 |
| `data/reefer_telematics_data.csv` | 5,000 rows × 9 columns, 50 trucks, 2025-01-01 to 2025-07-28 | `reefer_failure_predicted` | 4,457 vs 543; no missing values; a sample that differs from the BigQuery table |

## Method

1. Profile rows and NULLs; check duplicates with `SELECT DISTINCT`.
2. Impute `compressor_vibration` with `COALESCE(compressor_vibration, 40.0)`.
3. Add `temp_gap = ROUND(ABS(return_air_temp - set_point_temp), 2)`.
4. EDA: mean `temp_gap` 31.99 (Failure) vs 22.06 (Normal); vibration 41.06 vs 39.92.
5. Curate with `PARTITION BY DATE(timestamp)` and `CLUSTER BY truck_id`.
6. Train BigQuery ML `LOGISTIC_REG` on `maintenance_required` with `enable_global_explain = TRUE` and seven features.
7. Explain with `ML.GLOBAL_EXPLAIN`: `ambient_temp` ranks first (≈ 0.295), then `compressor_run_hours` (0.152), then `compressor_vibration`.
8. Dashboard in Looker Studio: 100 trucks, average cargo temperature 1.85 °C, 4,353 critical units, risk score 62 for unit RFR-0098.

## Key results

| Metric | Value |
|---|---|
| ROC AUC | 0.6271 |
| Decision threshold | 0.0257 |
| Recall | 1.0000 |
| Precision | 0.0881 |

At threshold 0.0257 the model flags every failure with precision 0.0881, a safety-first trade-off. AUC 0.63 is moderate: the output is a triage aid, not an autonomous decision.

## Repository contents

```
report/IS429-lab-report.docx        final lab report with screenshots
sql/bigquery-pipeline.sql           BigQuery SQL: cleaning, transformation, EDA, curation, modeling, explain
data/reefer_telematics_data.csv     5,000-row sample dataset
data/README.md                      dataset notes
```

## How to run and reproduce

The repository includes the SQL pipeline, report, and 5,000-row sample. It does not include the 50,000-row BigQuery table behind the reported numbers.

1. Open `sql/bigquery-pipeline.sql`. Blocks are separated by `===` headers and reference the dataset `is429-bda-raflyahmadjulyana.transabc_logistik`; replace that path with your own project and dataset.
2. Run the blocks in the BigQuery console in order: cleaning, transformation, EDA, curation, modeling, explain. Make the model name in the explain query match the one you created.
3. To reproduce the report's figures, load the 50,000-row `reefer_telematics` table. The bundled CSV has different columns, label name, and class balance, so it produces different results.
4. Rebuild the Looker Studio dashboard from the curated table if needed; the original report link no longer loads because its BigQuery source is gone (see Limitations).

## Team and course context

Sole author: Rafly Ahmad Julyana. The final exam had three questions weighted 40/20/40. PT TransABC Logistik is a fictional company.

## Limitations

- The 50,000-row, 2,610-NULL, and 45,647-versus-4,351 figures come from the lab report and cannot be re-derived from the bundled 5,000-row CSV.
- The telemetry is simulated and the company is fictional; no production fleet validation exists.
- ROC AUC 0.6271 is moderate; the result is the recall-versus-precision trade-off, not high accuracy.
- BigQuery ML selected the model automatically; no manual hyperparameter tuning.
- The Looker Studio dashboard linked in the lab report no longer loads: its data source, BigQuery table `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_final`, does not exist (verified 16 December 2026), so every tile shows a data-set configuration error. The dashboard screenshots in the report are the remaining evidence.
