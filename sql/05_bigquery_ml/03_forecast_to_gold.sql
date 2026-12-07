

-- 1. Preview hasil forecast 6 bulan (confidence level 90%)
SELECT *
FROM ML.FORECAST(
  MODEL `uas-dwh-refa21.gold.monthly_load_forecast_model`,
  STRUCT(
    6 AS horizon,
    0.90 AS confidence_level
  )
)
ORDER BY forecast_timestamp;

-- 2. Simpan hasil forecasting sebagai tabel permanen di dataset Gold
CREATE OR REPLACE TABLE `uas-dwh-refa21.gold.monthly_load_forecast` AS
SELECT *
FROM ML.FORECAST(
  MODEL `uas-dwh-refa21.gold.monthly_load_forecast_model`,
  STRUCT(
    6 AS horizon,
    0.90 AS confidence_level
  )
);
