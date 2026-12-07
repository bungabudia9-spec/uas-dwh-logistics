

SELECT
  c.customer_type,
  l.load_status,
  COUNT(*) AS total_loads
FROM `uas-dwh-refa21.silver.loads` AS l
LEFT JOIN `uas-dwh-refa21.silver.customers` AS c
  ON l.customer_id = c.customer_id
GROUP BY ROLLUP(
  c.customer_type,
  l.load_status
)
ORDER BY
  c.customer_type,
  l.load_status;
