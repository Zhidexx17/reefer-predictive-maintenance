=== Data Cleaning ===
#Memeriksa Missing Value
SELECT
  COUNT(*) AS total_rows,
  COUNTIF(ambient_temp IS NULL) AS missing_ambient,
  COUNTIF(compressor_vibration IS NULL) AS missing_vibration,
  COUNTIF(return_air_temp IS NULL) AS missing_return_air,
  COUNTIF(maintenance_required IS NULL) AS missing_label
FROM
  `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics`;
##############################
# 1. DATA CLEANING: Remove Duplicates 
CREATE OR REPLACE TABLE `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_cleaned` AS
SELECT DISTINCT
  *
FROM
  `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics`;
##############################
# 2. DATA CLEANING: Handle Missing Values (Imputation)
### Karena akun Sandbox tidak bisa pakai 'UPDATE', kita pakai 'CREATE OR REPLACE'
### dengan fungsi COALESCE untuk mengisi nilai NULL dengan 40.0.

CREATE OR REPLACE TABLE `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_cleaned` AS
SELECT
  timestamp,
  truck_id,
  ambient_temp,
  set_point_temp,
  return_air_temp,
  -- Logika Imputasi: Jika NULL, isi 40.0. Jika tidak, biarkan.
  COALESCE(compressor_vibration, 40.0) AS compressor_vibration,
  door_open_minutes,
  compressor_run_hours,
  maintenance_required
FROM
  `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_cleaned`;

=== Data Transformation===
##############################
#3. DATA TRANSFORMATION (Feature Engineering)
### Menambahkan kolom 'temp_gap' (Selisih Suhu) untuk analisis lebih lanjut
CREATE OR REPLACE TABLE `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_enriched` AS
SELECT
  *,
  ROUND(ABS(return_air_temp - set_point_temp), 2) AS temp_gap
FROM
  `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_cleaned`;

=== Exploratory Data Analysis (EDA) ===
##############################
# 4. DATA EXPLORATION (EDA)
### Menganalisis hubungan status kerusakan dengan getaran dan suhu.

SELECT
  CASE
    WHEN maintenance_required = 1 THEN 'Rusak (Danger)'
    ELSE 'Normal (Safe)'
  END AS status_unit,
  COUNT(*) AS jumlah_unit,
  ROUND(AVG(compressor_vibration), 2) AS rata_rata_getaran,
  ROUND(AVG(temp_gap), 2) AS rata_rata_gap_suhu
FROM
  `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_enriched`
GROUP BY
  1;

=== DATA CURATION ===
##############################
# 5. DATA CURATION: Storage Optimization
### Membuat tabel FINAL yang dioptimasi.
### Partition by DATE: Mempercepat query harian.
### Cluster by truck_id: Mempercepat pencarian riwayat truk tertentu.

CREATE OR REPLACE TABLE `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_final`
PARTITION BY DATE(timestamp)
CLUSTER BY truck_id
AS
SELECT * FROM `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_enriched`;

=== DATA MODELING ===
##############################
# TRAINING MODEL (Clasification_Model) 
### Menggunakan Logistic Regression standar dengan klasifikasi fitur 'Explainable AI' agar variabel yang paling mempengaruhi kerusakan dapat diketahui.

CREATE OR REPLACE MODEL `is429-bda-raflyahmadjulyana.transabc_logistik.transabc_ReeferPrediction_LogReg_Model`
OPTIONS(
  model_type='LOGISTIC_REG',
  input_label_cols=['maintenance_required'],
  enable_global_explain=TRUE,-- fitur Explainable AI yang dimaksud
  data_split_method='AUTO_SPLIT'
) AS
SELECT
  ambient_temp,
  set_point_temp,
  return_air_temp,
  compressor_vibration,
  door_open_minutes,
  compressor_run_hours,
  temp_gap,
  maintenance_required
FROM
  `is429-bda-raflyahmadjulyana.transabc_logistik.reefer_telematics_final`;

##############################
## EXPLAIN MODEL 

SELECT *
FROM ML.GLOBAL_EXPLAIN(MODEL `is429-bda-raflyahmadjulyana.transabc_logistik.transabc_ReeferPrediction_Logistic-Regression_model`)
ORDER BY attribution DESC;
