USE olist;

SELECT 'geolocation_zip_code_prefix', 'geolocation_lat', 'geolocation_lng', 'geolocation_city', 'geolocation_state'
UNION ALL
SELECT IFNULL(geolocation_zip_code_prefix, ''), IFNULL(geolocation_lat, ''), IFNULL(geolocation_lng, ''), IFNULL(geolocation_city, ''), IFNULL(geolocation_state, '')
FROM cleaned_geolocation
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cleaned_geolocation.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT 'order_id', 'customer_id', 'order_status', 'order_purchase_timestamp', 'order_approved_at', 'order_delivered_carrier_date', 'order_delivered_customer_date', 'order_estimated_delivery_date', 'delivery_status'
UNION ALL
SELECT IFNULL(order_id, ''), IFNULL(customer_id, ''), IFNULL(order_status, ''), IFNULL(order_purchase_timestamp, ''), IFNULL(order_approved_at, ''), IFNULL(order_delivered_carrier_date, ''), IFNULL(order_delivered_customer_date, ''), IFNULL(order_estimated_delivery_date, ''), IFNULL(delivery_status, '')
FROM cleaned_orders
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cleaned_orders.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT 'order_id', 'payment_sequential', 'payment_type', 'payment_installments', 'payment_value'
UNION ALL
SELECT IFNULL(order_id, ''), IFNULL(payment_sequential, ''), IFNULL(payment_type, ''), IFNULL(payment_installments, ''), IFNULL(payment_value, '')
FROM cleaned_order_payments
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/cleaned_order_payments.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';

SELECT 'case_id', 'activity', 'event_timestamp', 'order_status', 'delivery_status', 'customer_state'
UNION ALL
SELECT IFNULL(case_id, ''), IFNULL(activity, ''), IFNULL(event_timestamp, ''), IFNULL(order_status, ''), IFNULL(delivery_status, ''), IFNULL(customer_state, '')
FROM olist_event_log
INTO OUTFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_event_log.csv'
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';