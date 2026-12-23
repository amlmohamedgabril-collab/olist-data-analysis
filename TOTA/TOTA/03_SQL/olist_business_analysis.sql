USE olist;

-- السؤال الأول: ما هو إجمالي الإيرادات وعدد الطلبات المدفوعة ومتوسط قيمة الطلب الواحد؟
SELECT 
    COUNT(DISTINCT order_id) AS total_paid_orders,
    ROUND(SUM(payment_value), 2) AS total_revenue_brl,
    ROUND(SUM(payment_value) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM cleaned_order_payments;

-- السؤال الثاني: ما هي أعلى 10 فئات منتجات تحقيقا للإيرادات والمبيعات؟
SELECT 
    COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category,
    COUNT(oi.order_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS category_revenue
FROM cleaned_order_items oi
LEFT JOIN cleaned_products p ON oi.product_id = p.product_id
LEFT JOIN CLEANED_translation t ON p.product_category_name = t.product_category_name
GROUP BY category
ORDER BY category_revenue DESC
LIMIT 10;

-- السؤال الثالث: ما هي أكثر 10 ولايات برازيلية طلبا للشراء وكم تمثل نسبتها؟
SELECT 
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    ROUND(COUNT(o.order_id) * 100.0 / 99441, 2) AS share_percentage
FROM cleaned_orders o
JOIN CLEANED_customers c ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC
LIMIT 10;

-- السؤال الرابع: كيف يؤثر تأخير الشحن مقارنة بالتوصيل في الموعد على تقييم العملاء؟
SELECT 
    o.delivery_status,
    COUNT(DISTINCT o.order_id) AS orders_count,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM cleaned_orders o
JOIN CLEANED_order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY o.delivery_status;