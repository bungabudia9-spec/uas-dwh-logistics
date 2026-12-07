

CREATE OR REPLACE TABLE `uas-dwh-refa21.gold.monthly_delivery_trend` AS
SELECT
  DATE_TRUNC(load_date, MONTH) AS delivery_month,
  COUNT(DISTINCT load_id) AS total_loads,
  COUNT(DISTINCT IF(
    load_status = 'Completed',
    load_id,
    NULL
  )) AS completed_loads,
  COUNT(DISTINCT IF(
    load_status = 'Cancelled',
    load_id,
    NULL
  )) AS cancelled_loads,
  COUNT(DISTINCT IF(
    load_status = 'In Transit',
    load_id,
    NULL
  )) AS in_transit_loads,
  SAFE_DIVIDE(
    COUNT(DISTINCT IF(
      load_status = 'Completed',
      load_id,
      NULL
    )),
    COUNT(DISTINCT load_id)
  ) * 100 AS completion_rate_pct
FROM `uas-dwh-refa21.silver.loads`
WHERE load_date IS NOT NULL
GROUP BY delivery_month
ORDER BY delivery_month;
