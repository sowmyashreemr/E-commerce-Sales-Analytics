import sqlite3, glob, os
import pandas as pd

conn = sqlite3.connect("olist.db")
names = {
    "olist_orders_dataset": "orders",
    "olist_customers_dataset": "customers",
    "olist_order_items_dataset": "order_items",
    "olist_order_payments_dataset": "order_payments",
    "olist_order_reviews_dataset": "order_reviews",
    "olist_products_dataset": "products",
    "olist_sellers_dataset": "sellers",
    "product_category_name_translation": "product_category_name_translation",
}
for path in glob.glob("*.csv"):
    key = os.path.basename(path).replace(".csv", "")
    if key in names:
        pd.read_csv(path).to_sql(names[key], conn, if_exists="replace", index=False)
        print("loaded", names[key])
conn.close()