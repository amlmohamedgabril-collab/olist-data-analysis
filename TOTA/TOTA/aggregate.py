import pandas as pd
import os

clean_dir = r"C:\Users\Admin\Desktop\TOTA\02_CLEANED"

# دالة تقرأ الملفات وتحوّل أي ملف latin1 إلى UTF-8 تلقائياً لحمايته في Tableau
def read_and_fix_utf8(filename):
    path = os.path.join(clean_dir, filename)
    try:
        return pd.read_csv(path, encoding="utf-8")
    except UnicodeDecodeError:
        df = pd.read_csv(path, encoding="latin1")
        df.to_csv(path, index=False, encoding="utf-8-sig")
        return df

# 1. قراءة وتوحيد ترميز الجداول النظيفة
orders = read_and_fix_utf8("cleaned_orders.csv")
payments = read_and_fix_utf8("cleaned_order_payments.csv")
items = read_and_fix_utf8("cleaned_order_items.csv")
products = read_and_fix_utf8("cleaned_products.csv")
reviews = read_and_fix_utf8("cleaned_reviews.csv")
customers = read_and_fix_utf8("cleaned_customers.csv")
sellers = read_and_fix_utf8("cleaned_sellers.csv")
translation = read_and_fix_utf8("cleaned_translation.csv")

# 2. دمج الجداول وتنفيذ التجميع (Aggregations)
products_eng = products.merge(translation, on="product_category_name", how="left")
products_eng["category"] = products_eng["product_category_name_english"].fillna(products_eng["product_category_name"])

master = (
    orders.merge(customers, on="customer_id", how="left")
    .merge(items, on="order_id", how="inner")
    .merge(products_eng[["product_id", "category"]], on="product_id", how="left")
    .merge(sellers[["seller_id", "seller_state"]], on="seller_id", how="left")
)

agg_category = master.groupby("category", as_index=False).agg(
    total_orders=("order_id", "nunique"),
    total_items=("order_item_id", "count"),
    total_revenue=("price", "sum"),
    avg_price=("price", "mean"),
    avg_freight=("freight_value", "mean")
).round(2).sort_values("total_revenue", ascending=False)

orders_rev = orders.merge(customers, on="customer_id", how="left").merge(reviews, on="order_id", how="left")
agg_state_delivery = orders_rev.groupby(["customer_state", "delivery_status"], as_index=False).agg(
    orders_count=("order_id", "nunique"),
    avg_review_score=("review_score", "mean")
).round(2).sort_values("orders_count", ascending=False)

agg_payments = payments.groupby("payment_type", as_index=False).agg(
    transactions=("order_id", "count"),
    total_paid=("payment_value", "sum"),
    avg_installments=("payment_installments", "mean")
).round(2).sort_values("total_paid", ascending=False)

orders["order_month"] = pd.to_datetime(orders["order_purchase_timestamp"]).dt.to_period("M").astype(str)
monthly_orders = orders.merge(payments, on="order_id", how="inner")
agg_monthly = monthly_orders.groupby("order_month", as_index=False).agg(
    orders_count=("order_id", "nunique"),
    monthly_revenue=("payment_value", "sum")
).round(2).sort_values("order_month")

# 3. حفظ نتائج التجميع
try:
    output_excel = os.path.join(clean_dir, "Olist_Master_Aggregations.xlsx")
    with pd.ExcelWriter(output_excel) as writer:
        agg_category.to_excel(writer, sheet_name="By_Category", index=False)
        agg_state_delivery.to_excel(writer, sheet_name="By_State_Delivery", index=False)
        agg_payments.to_excel(writer, sheet_name="By_Payment_Type", index=False)
        agg_monthly.to_excel(writer, sheet_name="Monthly_Trend", index=False)
    print("\nSaved to: Olist_Master_Aggregations.xlsx")
except Exception:
    agg_category.to_csv(os.path.join(clean_dir, "agg_by_category.csv"), index=False, encoding="utf-8-sig")
    agg_state_delivery.to_csv(os.path.join(clean_dir, "agg_by_state_delivery.csv"), index=False, encoding="utf-8-sig")
    agg_payments.to_csv(os.path.join(clean_dir, "agg_by_payment_type.csv"), index=False, encoding="utf-8-sig")
    agg_monthly.to_csv(os.path.join(clean_dir, "agg_monthly_trend.csv"), index=False, encoding="utf-8-sig")
    print("\nSaved as 4 aggregated CSV files in 02_CLEANED!")

print("\n=== Master Aggregation Completed Successfully! ===")
print("\nTop 5 Categories:\n", agg_category.head(5).to_string(index=False))
print("\nPayment Methods Summary:\n", agg_payments.to_string(index=False))