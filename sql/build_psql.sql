-- Run from the repository root against a NEW, empty database using psql.
-- This file uses psql meta-commands, not pgAdmin Query Tool syntax.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL search_path TO public;
\ir 01_staging_table.sql
\copy public.stg_retail_sales (transaction_id, sale_date, customer_id, gender, age, product_category, quantity, price_per_unit, total_amount) FROM 'data/retail_sales_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
\ir 02_dim_customer.sql
\ir 03_dim_product.sql
\ir 04_dim_date.sql
\ir 05_fact_sales.sql
\ir 06_views.sql
\ir 08_data_validation.sql
COMMIT;
