-- ==========================================================
-- Project: Olist Brazilian E-Commerce
-- File: olist_load_and_validation.sql
-- Purpose: Load all 9 raw CSV datasets & validate row counts
-- ==========================================================

SET FOREIGN_KEY_CHECKS = 0;
USE olist;

-- 1. Load Customers
TRUNCATE TABLE customers;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 2. Load Geolocation
TRUNCATE TABLE geolocation;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_geolocation_dataset.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 3. Load Sellers
TRUNCATE TABLE sellers;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 4. Load Translation
TRUNCATE TABLE product_category_name_translation;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product_category_name_translation.csv'
INTO TABLE product_category_name_translation
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 5. Load Products
TRUNCATE TABLE products;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(product_id, @cat, @name_len, @desc_len, @photos, @weight, @length, @height, @width)
SET 
  product_category_name = NULLIF(@cat, ''),
  product_name_lenght = NULLIF(@name_len, ''),
  product_description_lenght = NULLIF(@desc_len, ''),
  product_photos_qty = NULLIF(@photos, ''),
  product_weight_g = NULLIF(@weight, ''),
  product_length_cm = NULLIF(@length, ''),
  product_height_cm = NULLIF(@height, ''),
  product_width_cm = NULLIF(@width, '');

-- 6. Load Orders
TRUNCATE TABLE orders;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(order_id, customer_id, order_status, @p_time, @app_at, @carr_date, @cust_date, @est_date)
SET 
  order_purchase_timestamp = NULLIF(@p_time, ''),
  order_approved_at = NULLIF(@app_at, ''),
  order_delivered_carrier_date = NULLIF(@carr_date, ''),
  order_delivered_customer_date = NULLIF(@cust_date, ''),
  order_estimated_delivery_date = NULLIF(@est_date, '');

-- 7. Load Order Items
TRUNCATE TABLE order_items;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 8. Load Order Payments
TRUNCATE TABLE order_payments;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 ROWS;

-- 9. Load Order Reviews
TRUNCATE TABLE order_reviews;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' ENCLOSED BY '"' ESCAPED BY '' LINES TERMINATED BY '\n' IGNORE 1 ROWS
(review_id, order_id, review_score, @title, @msg, @c_date, @a_date)
SET 
  review_comment_title = NULLIF(@title, ''),
  review_comment_message = NULLIF(@msg, ''),
  review_creation_date = NULLIF(TRIM(TRAILING '\r' FROM @c_date), ''),
  review_answer_timestamp = NULLIF(TRIM(TRAILING '\r' FROM @a_date), '');

SET FOREIGN_KEY_CHECKS = 1;

-- Validation Query
SELECT 'customers' AS table_name, COUNT(*) AS mysql_rows, SUM(customer_id IS NULL) AS null_pks FROM customers
UNION ALL SELECT 'geolocation', COUNT(*), SUM(geolocation_zip_code_prefix IS NULL) FROM geolocation
UNION ALL SELECT 'sellers', COUNT(*), SUM(seller_id IS NULL) FROM sellers
UNION ALL SELECT 'translation', COUNT(*), SUM(product_category_name IS NULL) FROM product_category_name_translation
UNION ALL SELECT 'products', COUNT(*), SUM(product_id IS NULL) FROM products
UNION ALL SELECT 'orders', COUNT(*), SUM(order_id IS NULL) FROM orders
UNION ALL SELECT 'order_items', COUNT(*), SUM(order_id IS NULL OR order_item_id IS NULL) FROM order_items
UNION ALL SELECT 'order_payments', COUNT(*), SUM(order_id IS NULL OR payment_sequential IS NULL) FROM order_payments
UNION ALL SELECT 'order_reviews', COUNT(*), SUM(review_id IS NULL OR order_id IS NULL) FROM order_reviews;