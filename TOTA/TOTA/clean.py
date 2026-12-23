import pandas as pd
import os

# إعداد مسارات الملفات (ينشئ مجلد 02_CLEANED تلقائياً)
raw_dir = r"C:\Users\Admin\Desktop\TOTA\01_RAW"
clean_dir = r"C:\Users\Admin\Desktop\TOTA\02_CLEANED"
os.makedirs(clean_dir, exist_ok=True)

# 1. تنظيف جدول التقييمات (Order Reviews)
reviews = pd.read_csv(os.path.join(raw_dir, "olist_order_reviews_dataset.csv"))
reviews_raw_count = len(reviews)

reviews = reviews.drop_duplicates(subset=["review_id", "order_id"]).copy()
reviews["review_comment_title"] = reviews["review_comment_title"].fillna("No Title").str.replace(r"[\r\n]+", " ", regex=True).str.strip()
reviews["review_comment_message"] = reviews["review_comment_message"].fillna("No Comment").str.replace(r"[\r\n]+", " ", regex=True).str.strip()
reviews.to_csv(os.path.join(clean_dir, "cleaned_reviews.csv"), index=False, encoding="utf-8-sig")

# 2. تنظيف جدول المنتجات (Products)
products = pd.read_csv(os.path.join(raw_dir, "olist_products_dataset.csv"))
products_raw_count = len(products)

products = products.drop_duplicates(subset=["product_id"]).copy()
products["product_category_name"] = products["product_category_name"].fillna("unknown").str.strip().str.lower()

num_cols = [
    "product_name_lenght", "product_description_lenght", "product_photos_qty",
    "product_weight_g", "product_length_cm", "product_height_cm", "product_width_cm"
]
for col in num_cols:
    products[col] = products[col].fillna(products[col].median())

products.to_csv(os.path.join(clean_dir, "cleaned_products.csv"), index=False, encoding="utf-8-sig")

# 3. تنظيف جدول عناصر الطلبات (Order Items)
items = pd.read_csv(os.path.join(raw_dir, "olist_order_items_dataset.csv"))
items_raw_count = len(items)

items = items.drop_duplicates(subset=["order_id", "order_item_id"]).copy()
items = items[(items["price"] > 0) & (items["freight_value"] >= 0)]
items.to_csv(os.path.join(clean_dir, "cleaned_order_items.csv"), index=False, encoding="utf-8-sig")

# طباعة ملخص النتائج للتوثيق والتصوير
summary = pd.DataFrame({
    "Table": ["cleaned_reviews", "cleaned_products", "cleaned_order_items"],
    "Raw Rows": [reviews_raw_count, products_raw_count, items_raw_count],
    "Clean Rows": [len(reviews), len(products), len(items)],
    "Remaining Nulls": [reviews.isnull().sum().sum(), products.isnull().sum().sum(), items.isnull().sum().sum()]
})
print("\n=== Python Data Cleaning Summary ===")
print(summary.to_string(index=False))