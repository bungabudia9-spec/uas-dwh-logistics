

-- 1. Periksa duplikasi Primary Key & NULL pada 14 tabel Silver
WITH quality_check AS (
  SELECT
    'customers' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS unique_ids,
    COUNTIF(customer_id IS NULL) AS null_ids
  FROM `uas-dwh-refa21.silver.customers`

  UNION ALL
  SELECT 'drivers', COUNT(*), COUNT(DISTINCT driver_id), COUNTIF(driver_id IS NULL)
  FROM `uas-dwh-refa21.silver.drivers`

  UNION ALL
  SELECT 'trucks', COUNT(*), COUNT(DISTINCT truck_id), COUNTIF(truck_id IS NULL)
  FROM `uas-dwh-refa21.silver.trucks`

  UNION ALL
  SELECT 'trailers', COUNT(*), COUNT(DISTINCT trailer_id), COUNTIF(trailer_id IS NULL)
  FROM `uas-dwh-refa21.silver.trailers`

  UNION ALL
  SELECT 'facilities', COUNT(*), COUNT(DISTINCT facility_id), COUNTIF(facility_id IS NULL)
  FROM `uas-dwh-refa21.silver.facilities`

  UNION ALL
  SELECT 'routes', COUNT(*), COUNT(DISTINCT route_id), COUNTIF(route_id IS NULL)
  FROM `uas-dwh-refa21.silver.routes`

  UNION ALL
  SELECT 'loads', COUNT(*), COUNT(DISTINCT load_id), COUNTIF(load_id IS NULL)
  FROM `uas-dwh-refa21.silver.loads`

  UNION ALL
  SELECT 'trips', COUNT(*), COUNT(DISTINCT trip_id), COUNTIF(trip_id IS NULL)
  FROM `uas-dwh-refa21.silver.trips`

  UNION ALL
  SELECT 'delivery_events', COUNT(*), COUNT(DISTINCT event_id), COUNTIF(event_id IS NULL)
  FROM `uas-dwh-refa21.silver.delivery_events`

  UNION ALL
  SELECT 'fuel_purchases', COUNT(*), COUNT(DISTINCT fuel_purchase_id), COUNTIF(fuel_purchase_id IS NULL)
  FROM `uas-dwh-refa21.silver.fuel_purchases`

  UNION ALL
  SELECT 'maintenance_records', COUNT(*), COUNT(DISTINCT maintenance_id), COUNTIF(maintenance_id IS NULL)
  FROM `uas-dwh-refa21.silver.maintenance_records`

  UNION ALL
  SELECT 'safety_incidents', COUNT(*), COUNT(DISTINCT incident_id), COUNTIF(incident_id IS NULL)
  FROM `uas-dwh-refa21.silver.safety_incidents`

  UNION ALL
  SELECT 'driver_monthly_metrics', COUNT(*), COUNT(DISTINCT driver_id), COUNTIF(driver_id IS NULL)
  FROM `uas-dwh-refa21.silver.driver_monthly_metrics`

  UNION ALL
  SELECT 'truck_utilization_metrics', COUNT(*), COUNT(DISTINCT truck_id), COUNTIF(truck_id IS NULL)
  FROM `uas-dwh-refa21.silver.truck_utilization_metrics`
)
SELECT
  table_name,
  total_rows,
  unique_ids,
  null_ids,
  total_rows - unique_ids - null_ids AS duplicate_excess,
  CASE
    WHEN null_ids = 0 AND total_rows = unique_ids THEN 'PASS'
    ELSE 'CHECK'
  END AS quality_status
FROM quality_check
ORDER BY table_name;

-- 2. Periksa struktur kolom kedua tabel metrik bulanan
SELECT
  table_name,
  column_name,
  data_type,
  ordinal_position
FROM `uas-dwh-refa21.silver.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name IN (
  'driver_monthly_metrics',
  'truck_utilization_metrics'
)
ORDER BY table_name, ordinal_position;

-- 3. Cek duplikasi berdasarkan kombinasi ID dan bulan (Composite Key)
WITH driver_check AS (
  SELECT
    driver_id,
    month,
    COUNT(*) AS jumlah
  FROM `uas-dwh-refa21.silver.driver_monthly_metrics`
  GROUP BY driver_id, month
),
truck_check AS (
  SELECT
    truck_id,
    month,
    COUNT(*) AS jumlah
  FROM `uas-dwh-refa21.silver.truck_utilization_metrics`
  GROUP BY truck_id, month
)
SELECT
  'driver_monthly_metrics' AS table_name,
  COUNT(*) AS unique_combinations,
  COUNTIF(jumlah > 1) AS duplicate_groups,
  SUM(IF(jumlah > 1, jumlah - 1, 0)) AS duplicate_excess
FROM driver_check

UNION ALL

SELECT
  'truck_utilization_metrics',
  COUNT(*),
  COUNTIF(jumlah > 1),
  SUM(IF(jumlah > 1, jumlah - 1, 0))
FROM truck_check;
