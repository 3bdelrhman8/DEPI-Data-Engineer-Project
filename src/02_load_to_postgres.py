import pandas as pd
from sqlalchemy import create_engine, text
import os

DB_USER = "postgres"
DB_PASSWORD = "123456"
DB_HOST = "host.docker.internal"
DB_PORT = "5432"
DB_NAME = "logistics_dw"

connection_string = f"postgresql://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
engine = create_engine(connection_string)

current_dir = os.getcwd()
PROJECT_ROOT = os.path.dirname(current_dir) if os.path.basename(current_dir) in ['src', 'notebooks'] else current_dir
RAW_DIR = os.path.join(PROJECT_ROOT, 'data', 'raw')

files_to_load = {
    "orders.csv": "orders",
    "order_items.csv": "order_items",
    "customers.csv": "customers",
    "locations.csv": "locations",
    "products.csv": "products",
    "sellers.csv": "sellers",
    "weather.csv": "weather_data_cleaned",
}

print("Starting data loading into PostgreSQL...\n")

for file_name, table_name in files_to_load.items():
    file_path = os.path.join(RAW_DIR, file_name)

    if os.path.exists(file_path):
        df = pd.read_csv(file_path)

        if table_name == "orders":
            for col in ["purchase_ts", "shipped_ts", "delivered_ts"]:
                df[col] = pd.to_datetime(df[col], errors="coerce")

            df["estimated_delivery_date"] = pd.to_datetime(
                df["estimated_delivery_date"], errors="coerce"
            ).dt.date

        if table_name == "weather_data_cleaned":
            df["weather_date"] = pd.to_datetime(
                df["weather_date"], errors="coerce"
            ).dt.date

        with engine.begin() as conn:
            conn.execute(text(f"TRUNCATE TABLE raw.{table_name};"))

        df.to_sql(table_name, engine, schema="raw", if_exists="append", index=False)

        print(
            f"Loaded: {file_name:<18} ---> "
            f"raw.{table_name:<22} | Rows: {df.shape[0]}"
        )
    else:
        print(f"Warning: {file_name} not found: {file_path}")

print("\nData loading completed.")