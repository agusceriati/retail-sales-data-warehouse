-- 06 | Analytical view for SQL reporting and reconciliation.
CREATE VIEW public.vw_sales_analysis AS
SELECT
    f.transaction_id,
    p.product_category,
    c.gender,
    c.age,
    d.sale_date,
    d.year,
    d.month,
    d.month_name,
    f.quantity,
    f.price_per_unit,
    f.total_amount
FROM public.fact_sales f
JOIN public.dim_customer c
    ON f.customer_key = c.customer_key
JOIN public.dim_product p
    ON f.product_key = p.product_key
JOIN public.dim_date d
    ON f.date_key = d.date_key;
