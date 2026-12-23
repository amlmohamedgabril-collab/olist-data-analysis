==========================================================
-- Project: Olist Brazilian E-Commerce - Stage 2: Data Cleaning
-- Tool: MySQL (3 Tables: Geolocation, Orders, Order Payments)
-- ==========================================================
USE olist;

-- 1. Clean Geolocation (Filter Brazil bounds + Deduplicate by Zip Code)
DROP TABLE IF EXISTS cleaned_geolocation;
CREATE TABLE cleaned_geolocation AS
SELECT 
    TRIM(geolocation_zip_code_prefix) AS geolocation_zip_code_prefix,
    ROUND(AVG(geolocation_lat), 6) AS geolocation_lat,
    ROUND(AVG(geolocation_lng), 6) AS geolocation_lng,
    LOWER(TRIM(MAX(geolocation_city))) AS geolocation_city,
    UPPER(TRIM(MAX(geolocation_state))) AS geolocation_state
FROM geolocation
WHERE geolocation_lat BETWEEN -34 AND 6
  AND geolocation_lng BETWEEN -74 AND -34
GROUP BY TRIM(geolocation_zip_code_prefix);

-- 2. Clean Orders (Standardize status & classify delivery performance)
DROP TABLE IF EXISTS cleaned_orders;
CREATE TABLE cleaned_orders AS
SELECT DISTINCT
    order_id,
    customer_id,
    LOWER(TRIM(order_status)) AS order_status,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    CASE 
        WHEN order_delivered_customer_date IS NULL THEN 'Not Delivered'
        WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 'Delayed'
        ELSE 'On Time'
    END AS delivery_status
FROM orders
WHERE order_id IS NOT NULL AND customer_id IS NOT NULL;

-- 3. Clean Order Payments (Remove zero/negative amounts & undefined types)
DROP TABLE IF EXISTS cleaned_order_payments;
CREATE TABLE cleaned_order_payments AS
SELECT DISTINCT
    order_id,
    payment_sequential,
    LOWER(TRIM(REPLACE(payment_type, '_', ' '))) AS payment_type,
    payment_installments,
    payment_value
FROM order_payments
WHERE order_id IS NOT NULL 
  AND payment_value > 0 
  AND payment_type <> 'not_defined';

-- Check row counts after cleaning (Take Screenshot of Result Grid)
SELECT 'cleaned_geolocation' AS table_name, COUNT(*) AS clean_rows FROM cleaned_geolocation
UNION ALL
SELECT 'cleaned_orders', COUNT(*) FROM cleaned_orders
UNION ALL
SELECT 'cleaned_order_payments', COUNT(*) FROM cleaned_order_payments;