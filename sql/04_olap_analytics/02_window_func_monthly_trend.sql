

SELECT
  delivery_month,
  total_loads,
  completed_loads,
  completion_rate_pct,
  SUM(total_loads) OVER (
    ORDER BY delivery_month
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
  ) AS cumulative_loads,
  LAG(total_loads) OVER (
    ORDER BY delivery_month
  ) AS previous_month_loads,
  total_loads - LAG(total_loads) OVER (
    ORDER BY delivery_month
  ) AS load_difference
FROM `uas-dwh-refa21.gold.monthly_delivery_trend`
ORDER BY delivery_month;
