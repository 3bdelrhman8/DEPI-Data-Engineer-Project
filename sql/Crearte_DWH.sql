CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE raw.customers (
    customer_id VARCHAR(32),
    city        VARCHAR(100),
    state       VARCHAR(2)
);

CREATE TABLE IF NOT EXISTS raw.orders (
    order_id VARCHAR(32),
    customer_id VARCHAR(32),
    order_status VARCHAR(30),
    purchase_ts TIMESTAMP,
    shipped_ts TIMESTAMP,
    delivered_ts TIMESTAMP,
    estimated_delivery_date DATE
);

CREATE TABLE IF NOT EXISTS raw.order_items (
    order_id VARCHAR(32),
    item_seq INTEGER,
    product_id VARCHAR(32),
    seller_id VARCHAR(32),
    price NUMERIC(10,2),
    freight_value NUMERIC(10,2)
);

CREATE TABLE IF NOT EXISTS raw.locations (
    location_id VARCHAR(10),
    state VARCHAR(2),
    city VARCHAR(100),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION
);

CREATE TABLE IF NOT EXISTS raw.products (
    product_id VARCHAR(32),
    category VARCHAR(100),
    weight_g INTEGER
);

CREATE TABLE IF NOT EXISTS raw.sellers (
    seller_id VARCHAR(32),
    city VARCHAR(100),
    state VARCHAR(2)
);

CREATE TABLE raw.weather_data_cleaned (
    location_id VARCHAR(10),
    weather_date DATE,
    temp_max_c NUMERIC(5,2),
    temp_min_c NUMERIC(5,2),
    precipitation_mm NUMERIC(8,2)
);