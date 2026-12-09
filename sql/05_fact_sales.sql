-- 05 | Sales fact table. Grain: one row per source transaction.
CREATE TABLE public.fact_sales (
    sales_key SERIAL PRIMARY KEY,
    transaction_id INTEGER NOT NULL UNIQUE,
    customer_key INTEGER NOT NULL REFERENCES public.dim_customer(customer_key),
    product_key INTEGER NOT NULL REFERENCES public.dim_product(product_key),
    date_key INTEGER NOT NULL REFERENCES public.dim_date(date_key),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    price_per_unit NUMERIC(10,2) NOT NULL CHECK (price_per_unit >= 0),
    total_amount NUMERIC(10,2) NOT NULL,
    CONSTRAINT ck_sales_amount CHECK (total_amount = quantity * price_per_unit)
);

INSERT INTO public.fact_sales (
    transaction_id, customer_key, product_key, date_key,
    quantity, price_per_unit, total_amount
)
SELECT s.transaction_id, c.customer_key, p.product_key, d.date_key,
       s.quantity, s.price_per_unit, s.total_amount
FROM public.stg_retail_sales s
JOIN public.dim_customer c ON c.customer_id = s.customer_id
JOIN public.dim_product p ON p.product_category = s.product_category
JOIN public.dim_date d ON d.sale_date = s.sale_date
ORDER BY s.transaction_id;
