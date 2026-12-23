-- ==========================================================
-- Project: Olist Brazilian E-Commerce - Stage 3: Process Mining
-- File: olist_process_mining.sql
-- Purpose: Build Event Log & Calculate Stage Bottlenecks
-- ==========================================================
USE olist;

-- 1. إنشاء جدول سجل الأحداث (Event Log) بتحويل التواريخ إلى مراحل متتالية
DROP TABLE IF EXISTS olist_event_log;
CREATE TABLE olist_event_log AS

-- المرحلة 1: إنشاء الطلب
SELECT 
    o.order_id AS case_id,
    '1. Order Placed' AS activity,
    o.order_purchase_timestamp AS event_timestamp,
    o.order_status,
    o.delivery_status,
    c.customer_state
FROM cleaned_orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_purchase_timestamp IS NOT NULL

UNION ALL

-- المرحلة 2: اعتماد الدفع
SELECT 
    o.order_id AS case_id,
    '2. Payment Approved' AS activity,
    o.order_approved_at AS event_timestamp,
    o.order_status,
    o.delivery_status,
    c.customer_state
FROM cleaned_orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_approved_at IS NOT NULL

UNION ALL

-- المرحلة 3: تسليم الشحنة لشركة النقل
SELECT 
    o.order_id AS case_id,
    '3. Handed to Carrier' AS activity,
    o.order_delivered_carrier_date AS event_timestamp,
    o.order_status,
    o.delivery_status,
    c.customer_state
FROM cleaned_orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_delivered_carrier_date IS NOT NULL

UNION ALL

-- المرحلة 4: تسليم الطلب للعميل
SELECT 
    o.order_id AS case_id,
    '4. Delivered to Customer' AS activity,
    o.order_delivered_customer_date AS event_timestamp,
    o.order_status,
    o.delivery_status,
    c.customer_state
FROM cleaned_orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL;

-- إضافة فهرس لتسريع الترتيب والاستعلامات
CREATE INDEX idx_event_case ON olist_event_log(case_id, event_timestamp);

-- 2. استعلام تحليل عنق الزجاجة (Bottleneck Analysis): متوسط الوقت بين كل مرحلة والأخرى
SELECT 
    COUNT(*) AS completed_orders,
    ROUND(AVG(TIMESTAMPDIFF(HOUR, order_purchase_timestamp, order_approved_at)), 1) AS avg_hours_to_approve,
    ROUND(AVG(TIMESTAMPDIFF(HOUR, order_approved_at, order_delivered_carrier_date)) / 24, 1) AS avg_days_seller_prep,
    ROUND(AVG(TIMESTAMPDIFF(HOUR, order_delivered_carrier_date, order_delivered_customer_date)) / 24, 1) AS avg_days_shipping,
    ROUND(AVG(TIMESTAMPDIFF(HOUR, order_purchase_timestamp, order_delivered_customer_date)) / 24, 1) AS total_avg_days
FROM cleaned_orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
  
  
  
  
USE olist;
SELECT order_status, COUNT(*) FROM cleaned_orders GROUP BY order_status;