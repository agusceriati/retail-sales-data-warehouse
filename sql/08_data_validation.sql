-- 08 | Reconciliation and quality checks (read-only; raises on failed assertions).
-- 1. Row counts. Expected for the supplied CSV: 1000, 1000, 3, 731, 1000, 1000.
SELECT 'stg_retail_sales' AS table_name, COUNT(*) AS total_rows FROM public.stg_retail_sales
UNION ALL SELECT 'dim_customer', COUNT(*) FROM public.dim_customer
UNION ALL SELECT 'dim_product', COUNT(*) FROM public.dim_product
UNION ALL SELECT 'dim_date', COUNT(*) FROM public.dim_date
UNION ALL SELECT 'fact_sales', COUNT(*) FROM public.fact_sales
UNION ALL SELECT 'vw_sales_analysis', COUNT(*) FROM public.vw_sales_analysis;

-- 2. Business metrics.
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT transaction_id) AS total_transactions,
       SUM(quantity) AS total_units_sold,
       SUM(total_amount) AS total_sales,
       ROUND(SUM(total_amount) / NULLIF(COUNT(DISTINCT transaction_id), 0), 2) AS average_order_value
FROM public.vw_sales_analysis;

-- 3. Invalid amounts, quantities or prices. Expected: zero.
SELECT COUNT(*) AS invalid_sales
FROM public.fact_sales
WHERE quantity IS NULL OR quantity <= 0 OR price_per_unit IS NULL
   OR price_per_unit < 0 OR total_amount IS NULL OR total_amount <> quantity * price_per_unit;

-- 4. Calendar coverage. Expected: 731 unique dates, zero missing.
SELECT MIN(sale_date) AS first_date, MAX(sale_date) AS last_date,
       COUNT(*) AS total_dates, COUNT(DISTINCT sale_date) AS unique_dates,
       MAX(sale_date) - MIN(sale_date) + 1 - COUNT(DISTINCT sale_date) AS missing_dates
FROM public.dim_date;

-- 5. Hard validation gate, including row-level source-to-fact reconciliation.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.stg_retail_sales) THEN
        RAISE EXCEPTION 'FAIL: staging empty';
    END IF;
    IF (SELECT COUNT(*) FROM public.stg_retail_sales) <> (SELECT COUNT(*) FROM public.fact_sales)
       OR (SELECT COUNT(*) FROM public.fact_sales) <> (SELECT COUNT(*) FROM public.vw_sales_analysis)
       OR (SELECT COUNT(*) FROM public.fact_sales) <> (SELECT COUNT(DISTINCT transaction_id) FROM public.fact_sales) THEN
        RAISE EXCEPTION 'FAIL: row counts or transaction grain';
    END IF;
    IF EXISTS (
        SELECT 1 FROM public.fact_sales
        WHERE quantity IS NULL OR quantity <= 0 OR price_per_unit IS NULL
           OR price_per_unit < 0 OR total_amount IS NULL OR total_amount <> quantity * price_per_unit
    ) THEN
        RAISE EXCEPTION 'FAIL: invalid fact amount, price or quantity';
    END IF;
    IF EXISTS (
        SELECT 1 FROM public.fact_sales f
        LEFT JOIN public.dim_customer c ON c.customer_key = f.customer_key
        LEFT JOIN public.dim_product p ON p.product_key = f.product_key
        LEFT JOIN public.dim_date d ON d.date_key = f.date_key
        WHERE c.customer_key IS NULL OR p.product_key IS NULL OR d.date_key IS NULL
    ) THEN
        RAISE EXCEPTION 'FAIL: orphan dimension key';
    END IF;
    IF EXISTS (
        SELECT customer_id FROM public.dim_customer GROUP BY customer_id HAVING COUNT(*) > 1
    ) OR EXISTS (
        SELECT product_category FROM public.dim_product GROUP BY product_category HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'FAIL: duplicate dimension business key';
    END IF;
    IF EXISTS (
        SELECT 1 FROM public.stg_retail_sales s
        FULL JOIN (
            SELECT f.transaction_id, d.sale_date, c.customer_id, c.gender, c.age,
                   p.product_category, f.quantity, f.price_per_unit, f.total_amount
            FROM public.fact_sales f
            JOIN public.dim_customer c ON c.customer_key = f.customer_key
            JOIN public.dim_product p ON p.product_key = f.product_key
            JOIN public.dim_date d ON d.date_key = f.date_key
        ) dw ON dw.transaction_id = s.transaction_id
        WHERE s.transaction_id IS NULL OR dw.transaction_id IS NULL
           OR ROW(s.sale_date, s.customer_id, s.gender, s.age, s.product_category,
                  s.quantity, s.price_per_unit, s.total_amount)
              IS DISTINCT FROM ROW(dw.sale_date, dw.customer_id, dw.gender, dw.age, dw.product_category,
                  dw.quantity, dw.price_per_unit, dw.total_amount)
    ) THEN
        RAISE EXCEPTION 'FAIL: source-to-warehouse mismatch';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM public.dim_date
        HAVING COUNT(*) = COUNT(DISTINCT sale_date)
           AND COUNT(*) = MAX(sale_date) - MIN(sale_date) + 1
           AND MIN(sale_date) = (SELECT date_trunc('year', MIN(sale_date)::timestamp)::date FROM public.stg_retail_sales)
           AND MAX(sale_date) = (SELECT (date_trunc('year', MAX(sale_date)::timestamp) + INTERVAL '1 year' - INTERVAL '1 day')::date FROM public.stg_retail_sales)
    ) THEN
        RAISE EXCEPTION 'FAIL: calendar is not continuous, unique and full-year';
    END IF;
    RAISE NOTICE 'PASS: data warehouse validation completed.';
END $$;
