import os
from urllib.parse import quote_plus

import pandas as pd
from sqlalchemy import create_engine

# ---------- SETTINGS ----------
USER = "root"
PASSWORD = "Password@123"
HOST = "localhost"
DATABASE = "olist_db"

DATA_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "data")

engine = create_engine(
    f"mysql+mysqlconnector://{USER}:{quote_plus(PASSWORD)}@{HOST}/{DATABASE}"
)


def read(file_name):
    path = os.path.join(DATA_DIR, file_name)
    try:
        return pd.read_csv(path)
    except UnicodeDecodeError:
        return pd.read_csv(path, encoding="latin-1")


# ---------- READ FILES ----------
print("Reading CSV files...")
orders = read("olist_orders_dataset.csv")
items = read("olist_order_items_dataset.csv")
customers = read("olist_customers_dataset.csv")
products = read("olist_products_dataset.csv")
payments = read("olist_order_payments_dataset.csv")
reviews = read("olist_order_reviews_dataset.csv")
sellers = read("olist_sellers_dataset.csv")
translation = read("product_category_name_translation.csv")

# ---------- CLEAN ORDERS ----------
print("\n--- Cleaning orders ---")
print("Rows before:", len(orders))

date_cols = [
    "order_purchase_timestamp",
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date",
    "order_estimated_delivery_date",
]
for col in date_cols:
    orders[col] = pd.to_datetime(orders[col])

orders["delivery_days"] = (
    orders["order_delivered_customer_date"] - orders["order_purchase_timestamp"]
).dt.days

delivered = orders["order_delivered_customer_date"].notnull()
orders["is_late"] = pd.Series(pd.NA, index=orders.index, dtype="Int64")
orders.loc[delivered, "is_late"] = (
    orders.loc[delivered, "order_delivered_customer_date"]
    > orders.loc[delivered, "order_estimated_delivery_date"]
).astype(int)

orders["purchase_year"] = orders["order_purchase_timestamp"].dt.year
orders["purchase_month"] = orders["order_purchase_timestamp"].dt.month

print("Orders with no delivery date:",
      orders["order_delivered_customer_date"].isnull().sum())

# ---------- CLEAN ORDER ITEMS ----------
items["shipping_limit_date"] = pd.to_datetime(items["shipping_limit_date"])

# ---------- CLEAN PRODUCTS ----------
print("\n--- Cleaning products ---")
print("Missing category before:", products["product_category_name"].isnull().sum())
products["product_category_name"] = products["product_category_name"].fillna("unknown")
products = products.merge(translation, on="product_category_name", how="left")
products["product_category_name_english"] = (
    products["product_category_name_english"].fillna("unknown")
)

# ---------- CLEAN REVIEWS ----------
print("\n--- Cleaning reviews ---")
print("Rows before:", len(reviews))
reviews = reviews[["review_id", "order_id", "review_score", "review_creation_date"]]
reviews = reviews.drop_duplicates(subset=["review_id", "order_id"])
reviews["review_creation_date"] = pd.to_datetime(reviews["review_creation_date"])
print("Rows after:", len(reviews))

# ---------- LOAD INTO MYSQL ----------
tables = {
    "orders": orders,
    "order_items": items,
    "customers": customers,
    "products": products,
    "order_payments": payments,
    "order_reviews": reviews,
    "sellers": sellers,
}

print("\n--- Loading into MySQL ---")
for name, df in tables.items():
    before = len(df)
    df = df.drop_duplicates()
    print(f"{name}: {before} rows -> {len(df)} after removing duplicates")
    df.to_sql(name, engine, if_exists="replace", index=False, chunksize=5000)
    print(f"{name}: loaded into MySQL")

print("\nDone!")