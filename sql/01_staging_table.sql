-- 01 | Create the typed staging table. Load CSV before running 02.
-- Fresh database only. See README for pgAdmin or psql import.
CREATE TABLE public.stg_retail_sales (
    transaction_id INTEGER,
    sale_date DATE,
    customer_id VARCHAR(50),
    gender VARCHAR(20),
    age INTEGER,
    product_category VARCHAR(100),
    quantity INTEGER,
    price_per_unit NUMERIC(10,2),
    total_amount NUMERIC(10,2)
);
