

-- 1. Masking data Customers
CREATE OR REPLACE VIEW `uas-dwh-refa21.silver.v_customers_masked` AS
SELECT
  customer_id,
  CONCAT('Customer_', customer_id) AS customer_name,
  customer_type,
  primary_freight_type,
  account_status
FROM `uas-dwh-refa21.silver.customers`;

-- 2. Masking data Drivers
CREATE OR REPLACE VIEW `uas-dwh-refa21.silver.v_drivers_masked` AS
SELECT
  driver_id,
  CONCAT('Driver_', driver_id) AS first_name,
  'MASKED' AS last_name,
  CONCAT('****', RIGHT(license_number, 4)) AS license_number,
  license_state,
  home_terminal,
  employment_status,
  cdl_class
FROM `uas-dwh-refa21.silver.drivers`;

-- 3. Masking Fuel Card Number
CREATE OR REPLACE VIEW `uas-dwh-refa21.silver.v_fuel_purchases_masked` AS
SELECT
  * REPLACE (
    CONCAT('****', RIGHT(fuel_card_number, 4)) AS fuel_card_number
  )
FROM `uas-dwh-refa21.silver.fuel_purchases`;

-- 4. Masking VIN Kendaraan
CREATE OR REPLACE VIEW `uas-dwh-refa21.silver.v_trucks_masked` AS
SELECT
  * REPLACE (
    CONCAT('***************', RIGHT(vin, 4)) AS vin
  )
FROM `uas-dwh-refa21.silver.trucks`;
