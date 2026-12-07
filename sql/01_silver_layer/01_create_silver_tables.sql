
-- 1. CUSTOMERS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.customers` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(customer_name), '') AS customer_name,
    NULLIF(TRIM(customer_type), '') AS customer_type,
    NULLIF(TRIM(primary_freight_type), '') AS primary_freight_type,
    NULLIF(TRIM(account_status), '') AS account_status
  )
FROM `uas-dwh-refa21.bronze.customers`;

-- 2. DELIVERY EVENTS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.delivery_events` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(event_id), '') AS event_id,
    NULLIF(TRIM(load_id), '') AS load_id,
    NULLIF(TRIM(trip_id), '') AS trip_id,
    NULLIF(TRIM(event_type), '') AS event_type,
    NULLIF(TRIM(facility_id), '') AS facility_id,
    NULLIF(TRIM(location_city), '') AS location_city,
    NULLIF(TRIM(location_state), '') AS location_state
  )
FROM `uas-dwh-refa21.bronze.delivery_events`;

-- 3. DRIVER MONTHLY METRICS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.driver_monthly_metrics` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(driver_id), '') AS driver_id
  )
FROM `uas-dwh-refa21.bronze.driver_monthly_metrics`;

-- 4. DRIVERS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.drivers` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(driver_id), '') AS driver_id,
    NULLIF(TRIM(first_name), '') AS first_name,
    NULLIF(TRIM(last_name), '') AS last_name,
    NULLIF(TRIM(license_number), '') AS license_number,
    NULLIF(TRIM(license_state), '') AS license_state,
    NULLIF(TRIM(home_terminal), '') AS home_terminal,
    NULLIF(TRIM(employment_status), '') AS employment_status,
    NULLIF(TRIM(cdl_class), '') AS cdl_class
  )
FROM `uas-dwh-refa21.bronze.drivers`;

-- 5. FACILITIES
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.facilities` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(facility_id), '') AS facility_id,
    NULLIF(TRIM(facility_name), '') AS facility_name,
    NULLIF(TRIM(facility_type), '') AS facility_type,
    NULLIF(TRIM(city), '') AS city,
    NULLIF(TRIM(state), '') AS state,
    NULLIF(TRIM(operating_hours), '') AS operating_hours
  )
FROM `uas-dwh-refa21.bronze.facilities`;

-- 6. FUEL PURCHASES
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.fuel_purchases` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(fuel_purchase_id), '') AS fuel_purchase_id,
    NULLIF(TRIM(trip_id), '') AS trip_id,
    NULLIF(TRIM(truck_id), '') AS truck_id,
    NULLIF(TRIM(driver_id), '') AS driver_id,
    NULLIF(TRIM(location_city), '') AS location_city,
    NULLIF(TRIM(location_state), '') AS location_state,
    NULLIF(TRIM(fuel_card_number), '') AS fuel_card_number
  )
FROM `uas-dwh-refa21.bronze.fuel_purchases`;

-- 7. LOADS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.loads` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(load_id), '') AS load_id,
    NULLIF(TRIM(customer_id), '') AS customer_id,
    NULLIF(TRIM(route_id), '') AS route_id,
    NULLIF(TRIM(load_type), '') AS load_type,
    NULLIF(TRIM(load_status), '') AS load_status,
    NULLIF(TRIM(booking_type), '') AS booking_type
  )
FROM `uas-dwh-refa21.bronze.loads`;

-- 8. MAINTENANCE RECORDS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.maintenance_records` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(maintenance_id), '') AS maintenance_id,
    NULLIF(TRIM(truck_id), '') AS truck_id,
    NULLIF(TRIM(maintenance_type), '') AS maintenance_type,
    NULLIF(TRIM(facility_location), '') AS facility_location,
    NULLIF(TRIM(service_description), '') AS service_description
  )
FROM `uas-dwh-refa21.bronze.maintenance_records`;

-- 9. ROUTES
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.routes` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(route_id), '') AS route_id,
    NULLIF(TRIM(origin_city), '') AS origin_city,
    NULLIF(TRIM(origin_state), '') AS origin_state,
    NULLIF(TRIM(destination_city), '') AS destination_city,
    NULLIF(TRIM(destination_state), '') AS destination_state
  )
FROM `uas-dwh-refa21.bronze.routes`;

-- 10. SAFETY INCIDENTS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.safety_incidents` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(incident_id), '') AS incident_id,
    NULLIF(TRIM(trip_id), '') AS trip_id,
    NULLIF(TRIM(truck_id), '') AS truck_id,
    NULLIF(TRIM(driver_id), '') AS driver_id,
    NULLIF(TRIM(incident_type), '') AS incident_type,
    NULLIF(TRIM(location_city), '') AS location_city,
    NULLIF(TRIM(location_state), '') AS location_state,
    NULLIF(TRIM(description), '') AS description
  )
FROM `uas-dwh-refa21.bronze.safety_incidents`;

-- 11. TRAILERS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.trailers` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(trailer_id), '') AS trailer_id,
    NULLIF(TRIM(trailer_type), '') AS trailer_type,
    NULLIF(TRIM(vin), '') AS vin,
    NULLIF(TRIM(status), '') AS status,
    NULLIF(TRIM(current_location), '') AS current_location
  )
FROM `uas-dwh-refa21.bronze.trailers`;

-- 12. TRIPS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.trips` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(trip_id), '') AS trip_id,
    NULLIF(TRIM(load_id), '') AS load_id,
    NULLIF(TRIM(driver_id), '') AS driver_id,
    NULLIF(TRIM(truck_id), '') AS truck_id,
    NULLIF(TRIM(trailer_id), '') AS trailer_id,
    NULLIF(TRIM(trip_status), '') AS trip_status
  )
FROM `uas-dwh-refa21.bronze.trips`;

-- 13. TRUCK UTILIZATION METRICS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.truck_utilization_metrics` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(truck_id), '') AS truck_id
  )
FROM `uas-dwh-refa21.bronze.truck_utilization_metrics`;

-- 14. TRUCKS
CREATE OR REPLACE TABLE `uas-dwh-refa21.silver.trucks` AS
SELECT
  * REPLACE (
    NULLIF(TRIM(truck_id), '') AS truck_id,
    NULLIF(TRIM(make), '') AS make,
    NULLIF(TRIM(vin), '') AS vin,
    NULLIF(TRIM(fuel_type), '') AS fuel_type,
    NULLIF(TRIM(status), '') AS status,
    NULLIF(TRIM(home_terminal), '') AS home_terminal
  )
FROM `uas-dwh-refa21.bronze.trucks`;
