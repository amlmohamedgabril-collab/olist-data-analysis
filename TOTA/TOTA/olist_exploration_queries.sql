-- =====================================================================
-- Olist project - Stage 4: Data Exploration and Aggregation (MySQL)
-- 17 queries: joins (Q1-Q8), subqueries (Q9, Q13, Q15), CTEs (Q10, Q12, Q14),
-- window functions (Q10, Q11, Q12, Q14), GROUP BY / HAVING (Q13, Q15, Q16, Q17),
-- CASE WHEN (Q8, Q14).
-- Run one query at a time: select its lines, then Ctrl + Enter.
-- Requires: olist_sql_cleaning.sql and load_cleaned_tables.sql were run.
-- =====================================================================

USE olist;

-- ---------------------------------------------------------------------
-- Q1: Top 10 categories by revenue (join of 3 tables)
-- ---------------------------------------------------------------------
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name) AS category,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS revenue
FROM cleaned_order_items oi
JOIN cleaned_products p ON oi.product_id = p.product_id
LEFT JOIN cleaned_translation t ON p.product_category_name = t.product_category_name
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q2: Revenue and number of orders by customer state (join of 3 tables)
-- ---------------------------------------------------------------------
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(oi.price), 2) AS revenue
FROM cleaned_orders o
JOIN cleaned_customers c    ON o.customer_id = c.customer_id
JOIN cleaned_order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY revenue DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q3: Orders that have no items (LEFT JOIN + IS NULL)
-- ---------------------------------------------------------------------
SELECT
    o.order_status,
    COUNT(*) AS orders_without_items
FROM cleaned_orders o
LEFT JOIN cleaned_order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY orders_without_items DESC;

-- ---------------------------------------------------------------------
-- Q4: Revenue by state and category (join of 5 tables)
-- ---------------------------------------------------------------------
SELECT
    c.customer_state,
    COALESCE(t.product_category_name_english, p.product_category_name) AS category,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS revenue
FROM cleaned_orders o
JOIN cleaned_customers c    ON o.customer_id = c.customer_id
JOIN cleaned_order_items oi ON o.order_id = oi.order_id
JOIN cleaned_products p     ON oi.product_id = p.product_id
LEFT JOIN cleaned_translation t ON p.product_category_name = t.product_category_name
GROUP BY c.customer_state, category
ORDER BY revenue DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q5: Effect of delivery performance on review score (join orders + reviews)
-- ---------------------------------------------------------------------
SELECT
    o.delivery_status,
    COUNT(DISTINCT o.order_id) AS orders,
    COUNT(r.review_id) AS reviews,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM cleaned_orders o
JOIN cleaned_order_reviews r ON o.order_id = r.order_id
GROUP BY o.delivery_status
ORDER BY avg_review_score DESC;

-- ---------------------------------------------------------------------
-- Q6: Top 10 sellers by revenue (join items + sellers)
-- ---------------------------------------------------------------------
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS orders,
    COUNT(*) AS items_sold,
    ROUND(SUM(oi.price), 2) AS revenue
FROM cleaned_order_items oi
JOIN cleaned_sellers s ON oi.seller_id = s.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY revenue DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q7: Payment types: orders, total paid, installments and share
--     (join payments + orders, with a scalar subquery)
-- ---------------------------------------------------------------------
SELECT
    p.payment_type,
    COUNT(DISTINCT o.order_id) AS orders,
    COUNT(*) AS payments,
    ROUND(SUM(p.payment_value), 2) AS total_paid,
    ROUND(AVG(p.payment_installments), 2) AS avg_installments,
    ROUND(SUM(p.payment_value) * 100.0 /
          (SELECT SUM(payment_value) FROM cleaned_order_payments), 2) AS share_pct
FROM cleaned_order_payments p
JOIN cleaned_orders o ON p.order_id = o.order_id
GROUP BY p.payment_type
ORDER BY total_paid DESC;

-- ---------------------------------------------------------------------
-- Q8: Same-state vs cross-state delivery (join of 5 tables, CASE WHEN)
-- ---------------------------------------------------------------------
SELECT
    CASE WHEN c.customer_state = s.seller_state
         THEN 'Same state' ELSE 'Different state' END AS shipping_type,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date,
                       o.order_purchase_timestamp)), 2) AS avg_delivery_days,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM cleaned_orders o
JOIN cleaned_customers c      ON o.customer_id = c.customer_id
JOIN cleaned_order_items oi   ON o.order_id = oi.order_id
JOIN cleaned_sellers s        ON oi.seller_id = s.seller_id
JOIN cleaned_order_reviews r  ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY shipping_type;

-- ---------------------------------------------------------------------
-- Q9: Customers who spent more than the average customer (subqueries)
-- ---------------------------------------------------------------------
SELECT
    t.customer_unique_id,
    ROUND(t.total_spent, 2) AS total_spent
FROM (
    SELECT c.customer_unique_id, SUM(oi.price) AS total_spent
    FROM cleaned_orders o
    JOIN cleaned_customers c    ON o.customer_id = c.customer_id
    JOIN cleaned_order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
) t
WHERE t.total_spent > (
    SELECT AVG(x.total_spent)
    FROM (
        SELECT c2.customer_unique_id, SUM(oi2.price) AS total_spent
        FROM cleaned_orders o2
        JOIN cleaned_customers c2    ON o2.customer_id = c2.customer_id
        JOIN cleaned_order_items oi2 ON o2.order_id = oi2.order_id
        GROUP BY c2.customer_unique_id
    ) x
)
ORDER BY t.total_spent DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q10: Monthly revenue and month-over-month growth (CTE + LAG)
-- ---------------------------------------------------------------------
WITH monthly AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        ROUND(SUM(oi.price), 2) AS revenue
    FROM cleaned_orders o
    JOIN cleaned_order_items oi ON o.order_id = oi.order_id
    GROUP BY order_month
)
SELECT
    order_month,
    revenue,
    LAG(revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY order_month))
          * 100.0 / LAG(revenue) OVER (ORDER BY order_month), 2) AS mom_growth_pct
FROM monthly
ORDER BY order_month;

-- ---------------------------------------------------------------------
-- Q11: Top 3 categories in each of the 3 biggest states (ROW_NUMBER window)
-- ---------------------------------------------------------------------
WITH state_category AS (
    SELECT
        c.customer_state,
        COALESCE(t.product_category_name_english, p.product_category_name) AS category,
        ROUND(SUM(oi.price), 2) AS revenue
    FROM cleaned_orders o
    JOIN cleaned_customers c    ON o.customer_id = c.customer_id
    JOIN cleaned_order_items oi ON o.order_id = oi.order_id
    JOIN cleaned_products p     ON oi.product_id = p.product_id
    LEFT JOIN cleaned_translation t ON p.product_category_name = t.product_category_name
    WHERE c.customer_state IN ('SP', 'RJ', 'MG')
    GROUP BY c.customer_state, category
),
ranked AS (
    SELECT
        customer_state, category, revenue,
        ROW_NUMBER() OVER (PARTITION BY customer_state ORDER BY revenue DESC) AS rank_in_state
    FROM state_category
)
SELECT customer_state, rank_in_state, category, revenue
FROM ranked
WHERE rank_in_state <= 3
ORDER BY customer_state, rank_in_state;

-- ---------------------------------------------------------------------
-- Q12: Running (cumulative) revenue by month (CTE + SUM() OVER)
-- ---------------------------------------------------------------------
WITH monthly AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        SUM(oi.price) AS revenue
    FROM cleaned_orders o
    JOIN cleaned_order_items oi ON o.order_id = oi.order_id
    GROUP BY order_month
)
SELECT
    order_month,
    ROUND(revenue, 2) AS revenue,
    ROUND(SUM(revenue) OVER (ORDER BY order_month), 2) AS running_revenue
FROM monthly
ORDER BY order_month;

-- ---------------------------------------------------------------------
-- Q13: States with slower delivery than the national average
--      (GROUP BY + HAVING + subquery, delivered orders only, 100+ orders)
-- ---------------------------------------------------------------------
SELECT
    c.customer_state,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)), 2) AS avg_delivery_days
FROM cleaned_orders o
JOIN cleaned_customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 100
   AND AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)) > (
        SELECT AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp))
        FROM cleaned_orders
        WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
   )
ORDER BY avg_delivery_days DESC;

-- ---------------------------------------------------------------------
-- Q14: Order value bands (CTE + CASE WHEN + window percentage)
-- ---------------------------------------------------------------------
WITH order_value AS (
    SELECT order_id, SUM(price) AS value
    FROM cleaned_order_items
    GROUP BY order_id
),
banded AS (
    SELECT
        CASE WHEN value < 50  THEN '1 - Low (under 50)'
             WHEN value < 150 THEN '2 - Medium (50 to 150)'
             ELSE '3 - High (150 and above)' END AS band,
        value
    FROM order_value
)
SELECT
    band,
    COUNT(*) AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders,
    ROUND(SUM(value), 2) AS revenue,
    ROUND(SUM(value) * 100.0 / SUM(SUM(value)) OVER (), 2) AS pct_of_revenue
FROM banded
GROUP BY band
ORDER BY band;

-- ---------------------------------------------------------------------
-- Q15: Sellers with more orders than the average seller
--      (GROUP BY + HAVING + subquery). Change LIMIT 10 to see all of them.
-- ---------------------------------------------------------------------
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS orders
FROM cleaned_order_items
GROUP BY seller_id
HAVING COUNT(DISTINCT order_id) > (
    SELECT AVG(n)
    FROM (
        SELECT COUNT(DISTINCT order_id) AS n
        FROM cleaned_order_items
        GROUP BY seller_id
    ) t
)
ORDER BY orders DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q16: Late delivery rate by category (categories with 500+ delivered orders)
-- ---------------------------------------------------------------------
SELECT
    COALESCE(t.product_category_name_english, p.product_category_name) AS category,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(AVG(o.delivery_status = 'Delayed') * 100, 2) AS late_pct
FROM cleaned_orders o
JOIN cleaned_order_items oi ON o.order_id = oi.order_id
JOIN cleaned_products p     ON oi.product_id = p.product_id
LEFT JOIN cleaned_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY category
HAVING COUNT(DISTINCT o.order_id) >= 500
ORDER BY late_pct DESC
LIMIT 10;

-- ---------------------------------------------------------------------
-- Q17: Repeat customers (HAVING COUNT > 1) - matches Repeat Customer % in Power BI
-- ---------------------------------------------------------------------
SELECT
    COUNT(*) AS repeat_customers,
    (SELECT COUNT(DISTINCT customer_unique_id) FROM cleaned_customers) AS total_customers,
    ROUND(COUNT(*) * 100.0 /
          (SELECT COUNT(DISTINCT customer_unique_id) FROM cleaned_customers), 2) AS repeat_pct
FROM (
    SELECT c.customer_unique_id
    FROM cleaned_orders o
    JOIN cleaned_customers c ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
    HAVING COUNT(DISTINCT o.order_id) > 1
) r;
