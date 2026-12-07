

-- Opsional: Inspeksi kolom tabel sumber sebelum membuat tabel Gold 4
SELECT
  table_name,
  column_name,
  data_type
FROM `uas-dwh-refa21.silver.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name IN ('trips', 'loads', 'drivers', 'driver_monthly_metrics')
ORDER BY table_name, ordinal_position;

-- Membuat tabel gold.driver_performance
CREATE OR REPLACE TABLE `uas-dwh-refa21.gold.driver_performance` AS
SELECT
  t.driver_id,
  CONCAT(
    d.first_name,
    ' ',
    d.last_name
  ) AS driver_name,
  COUNT(DISTINCT t.trip_id) AS total_trips,
  COUNT(DISTINCT t.load_id) AS total_loads,
  COUNT(DISTINCT IF(
    l.load_status = 'Completed',
    l.load_id,
    NULL
  )) AS completed_loads,
  COUNT(DISTINCT IF(
    l.load_status = 'Cancelled',
    l.load_id,
    NULL
  )) AS cancelled_loads
FROM `uas-dwh-refa21.silver.trips` AS t
LEFT JOIN `uas-dwh-refa21.silver.loads` AS l
  ON t.load_id = l.load_id
LEFT JOIN `uas-dwh-refa21.silver.drivers` AS d
  ON t.driver_id = d.driver_id
GROUP BY
  t.driver_id,
  d.first_name,
  d.last_name;
