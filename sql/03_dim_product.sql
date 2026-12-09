-- 03 | Product dimension, at category (not SKU) grain.
CREATE TABLE public.dim_product (
    product_key SERIAL PRIMARY KEY,
    product_category VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO public.dim_product (product_category)
SELECT DISTINCT product_category
FROM public.stg_retail_sales
ORDER BY product_category;
