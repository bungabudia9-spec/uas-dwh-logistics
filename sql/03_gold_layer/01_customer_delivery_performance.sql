
CREATE OR REPLACE TABLE `uas-dwh-refa21.gold.customer_delivery_performance` AS
SELECT
  l.customer_id,
  c.customer_name,
  COUNT(DISTINCT l.load_id) AS total_loads,
  COUNT(DISTINCT t.trip_id) AS total_trips,
  COUNTIF(l.load_status = 'Completed') AS completed_loads,
  COUNTIF(l.load_status = 'Cancelled') AS cancelled_loads
FROM `uas-dwh-refa21.silver.loads` AS l
LEFT JOIN `uas-dwh-refa21.silver.customers` AS c
  ON l.customer_id = c.customer_id
LEFT JOIN `uas-dwh-refa21.silver.trips` AS t
  ON l.load_id = t.load_id
GROUP BY
  l.customer_id,
  c.customer_name;
