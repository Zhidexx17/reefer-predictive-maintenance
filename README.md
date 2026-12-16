# Reefer Predictive Maintenance

Predicting cooling-system (reefer) failures in a cold-chain fleet with BigQuery SQL, BigQuery ML, and Looker Studio.

`IS429 Big Data Analytics` · class C / lab CL · semester 3, odd semester 2025/2026 · individual final exam · Rafly Ahmad Julyana · BigQuery · BigQuery ML · Looker Studio

![Looker Studio reefer monitoring dashboard: total trucks, average cargo temperature, critical units, temperature and vibration trend, and repair priority list](figures/dashboard-looker-studio.png)

*Looker Studio dashboard (screenshot): 100 trucks, average cargo temperature 1.85 °C, 4,353 critical units, a cargo-temperature / compressor-vibration trend, and a repair priority list. Live report: [Dashboard TransABC](https://lookerstudio.google.com/reporting/e9a16792-5937-4f8a-a019-5e82df20bb0e) (verified 16 December 2026, data refreshed 12:39 WIB).*

## Overview

The project analyzes simulated IoT telemetry from the cold-chain fleet of PT TransABC Logistik (fictional, Transportation sector) to flag reefers due for maintenance. It covers profiling, cleaning, feature engineering, EDA, table curation, a logistic-regression model with global attribution, and a public Looker Studio dashboard (screenshot above, live link in the caption).

## Data

Both files share nine fields: `timestamp`, `truck_id`, `ambient_temp`, `set_point_temp`, `return_air_temp`, `compressor_vibration`, `door_open_minutes`, `compressor_run_hours`, and a maintenance label. The telemetry is simulated and distributed with the course assignment.

| File | Size | Label | Notes |
|---|---|---|---|
| `data/reefer_telematics_final.csv` | 50,000 rows × 10 columns, 100 trucks, 2025-01-01 to 2025-03-31 | `maintenance_required` | Curated `reefer_telematics_final`: duplicates removed, `compressor_vibration` imputed with 40.0, `temp_gap` added. Classes 45,647 / 4,353. |
| `data/reefer_telematics_data.csv` | 5,000 rows × 9 columns, 50 trucks, 2025-01-01 to 2025-07-28 | `reefer_failure_predicted` | Separate simulated sample distributed with the assignment (4,457 vs 543, no missing values); not the source of the reported numbers |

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
report/IS429-lab-report.docx       final lab report with screenshots
sql/bigquery-pipeline.sql          BigQuery SQL: cleaning, transformation, EDA, curation, modeling, explain
data/reefer_telematics_final.csv   curated 50,000-row table (cleaning applied, temp_gap included)
data/reefer_telematics_data.csv    5,000-row course sample (separate draw)
data/README.md                     dataset notes
figures/dashboard-looker-studio.png  Looker Studio dashboard screenshot
```

## How to run and reproduce

The repository includes the SQL pipeline, the report, the curated 50,000-row table, and the 5,000-row course sample.

1. Open `sql/bigquery-pipeline.sql`. Blocks are separated by `===` headers and reference the dataset `is429-bda-raflyahmadjulyana.transabc_logistik`; replace that path with your own project and dataset.
2. Upload `data/reefer_telematics_final.csv` to BigQuery as table `reefer_telematics_final`: it already has the cleaning blocks applied (duplicates removed, `compressor_vibration` imputed with 40.0, `temp_gap` added). Run the modeling block and the `ML.GLOBAL_EXPLAIN` query against it. To redo the cleaning from the raw table, load the raw 50,000-row `reefer_telematics` table instead and run the blocks in order.
3. Make the model name in the explain query match the one you created.
4. Open the Looker Studio dashboard through the link in the caption (verified again on 16 December 2026); to rebuild it, recreate the report from `reefer_telematics_final`.

## Team and course context

Sole author: Rafly Ahmad Julyana. The final exam had three questions weighted 40/20/40. PT TransABC Logistik is a fictional company.

## Limitations

- `data/reefer_telematics_final.csv` is the curated table, so the raw 2,610 NULL values cannot be re-counted from it. The lab report prints the class-1 count as 4,351, while the CSV has 4,353 class-1 rows (class 0: 45,647; total 50,000).
- The telemetry is simulated and the company is fictional; no production fleet validation exists.
- ROC AUC 0.6271 is moderate; the result is the recall-versus-precision trade-off, not high accuracy.
- BigQuery ML selected the model automatically; no manual hyperparameter tuning.
- The Looker Studio dashboard depends on the BigQuery table `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_final`: when that table was unavailable earlier on 16 December 2026 every tile showed a data-set configuration error; later the same day the dashboard loaded again (verified 16 December 2026, data refreshed 12:39 WIB). A screenshot is included at `figures/dashboard-looker-studio.png`.
