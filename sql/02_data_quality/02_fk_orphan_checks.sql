
-- 1. Validasi Foreign Key antar tabel Silver
SELECT
  'loads -> customers' AS relationship,
  COUNTIF(c.customer_id IS NULL) AS orphan_records
FROM `uas-dwh-refa21.silver.loads` AS l
LEFT JOIN `uas-dwh-refa21.silver.customers` AS c
  ON l.customer_id = c.customer_id

UNION ALL

SELECT
  'loads -> routes',
  COUNTIF(r.route_id IS NULL)
FROM `uas-dwh-refa21.silver.loads` AS l
LEFT JOIN `uas-dwh-refa21.silver.routes` AS r
  ON l.route_id = r.route_id

UNION ALL

SELECT
  'trips -> loads',
  COUNTIF(l.load_id IS NULL)
FROM `uas-dwh-refa21.silver.trips` AS t
LEFT JOIN `uas-dwh-refa21.silver.loads` AS l
  ON t.load_id = l.load_id

UNION ALL

SELECT
  'trips -> drivers',
  COUNTIF(d.driver_id IS NULL)
FROM `uas-dwh-refa21.silver.trips` AS t
LEFT JOIN `uas-dwh-refa21.silver.drivers` AS d
  ON t.driver_id = d.driver_id

UNION ALL

SELECT
  'trips -> trucks',
  COUNTIF(k.truck_id IS NULL)
FROM `uas-dwh-refa21.silver.trips` AS t
LEFT JOIN `uas-dwh-refa21.silver.trucks` AS k
  ON t.truck_id = k.truck_id

UNION ALL

SELECT
  'delivery_events -> loads',
  COUNTIF(l.load_id IS NULL)
FROM `uas-dwh-refa21.silver.delivery_events` AS e
LEFT JOIN `uas-dwh-refa21.silver.loads` AS l
  ON e.load_id = l.load_id

UNION ALL

SELECT
  'delivery_events -> trips',
  COUNTIF(t.trip_id IS NULL)
FROM `uas-dwh-refa21.silver.delivery_events` AS e
LEFT JOIN `uas-dwh-refa21.silver.trips` AS t
  ON e.trip_id = t.trip_id;

-- 2. Investigasi 2 relasi CHECK (trips -> drivers dan trips -> trucks)
-- Investigasi relasi trips -> drivers
SELECT
  'trips -> drivers' AS relationship,
  COUNT(*) AS total_trips,
  COUNTIF(t.driver_id IS NULL) AS null_driver_id,
  COUNTIF(
    t.driver_id IS NOT NULL
    AND d.driver_id IS NULL
  ) AS unmatched_driver_id,
  COUNTIF(d.driver_id IS NOT NULL) AS matched_driver_id
FROM `uas-dwh-refa21.silver.trips` AS t
LEFT JOIN `uas-dwh-refa21.silver.drivers` AS d
  ON t.driver_id = d.driver_id

UNION ALL

-- Investigasi relasi trips -> trucks
SELECT
  'trips -> trucks',
  COUNT(*),
  COUNTIF(t.truck_id IS NULL),
  COUNTIF(
    t.truck_id IS NOT NULL
    AND k.truck_id IS NULL
  ),
  COUNTIF(k.truck_id IS NOT NULL)
FROM `uas-dwh-refa21.silver.trips` AS t
LEFT JOIN `uas-dwh-refa21.silver.trucks` AS k
  ON t.truck_id = k.truck_id;
