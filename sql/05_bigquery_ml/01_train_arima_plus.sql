

CREATE OR REPLACE MODEL `uas-dwh-refa21.gold.monthly_load_forecast_model`
OPTIONS (
  MODEL_TYPE = 'ARIMA_PLUS',
  TIME_SERIES_TIMESTAMP_COL = 'delivery_month',
  TIME_SERIES_DATA_COL = 'total_loads',
  DATA_FREQUENCY = 'MONTHLY',
  AUTO_ARIMA = TRUE
) AS
SELECT
  delivery_month,
  total_loads
FROM `uas-dwh-refa21.gold.monthly_delivery_trend`
WHERE total_loads IS NOT NULL;
