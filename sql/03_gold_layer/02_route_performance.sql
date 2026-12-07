

CREATE OR REPLACE TABLE `uas-dwh-refa21.gold.route_performance` AS
SELECT
  l.route_id,
  r.origin_city,
  r.origin_state,
  r.destination_city,
  r.destination_state,
  COUNT(DISTINCT l.load_id) AS total_loads,
  COUNT(DISTINCT t.trip_id) AS total_trips,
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
FROM `uas-dwh-refa21.silver.loads` AS l
LEFT JOIN `uas-dwh-refa21.silver.routes` AS r
  ON l.route_id = r.route_id
LEFT JOIN `uas-dwh-refa21.silver.trips` AS t
  ON l.load_id = t.load_id
GROUP BY
  l.route_id,
  r.origin_city,
  r.origin_state,
  r.destination_city,
  r.destination_state;
