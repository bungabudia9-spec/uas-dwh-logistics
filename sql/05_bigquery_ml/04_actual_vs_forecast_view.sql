

SELECT
  delivery_month AS month,
  'Actual' AS series,
  CAST(total_loads AS FLOAT64) AS loads
FROM `uas-dwh-refa21.gold.monthly_delivery_trend`

UNION ALL

SELECT
  DATE(forecast_timestamp) AS month,
  'Forecast' AS series,
  forecast_value AS loads
FROM `uas-dwh-refa21.gold.monthly_load_forecast`

ORDER BY month;
