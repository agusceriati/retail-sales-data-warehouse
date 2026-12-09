-- 02 | Validate source and build customer dimension.
-- Grain: one row per customer_id; no historical attributes in this snapshot.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.stg_retail_sales) THEN
        RAISE EXCEPTION 'Staging is empty. Import the CSV first.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM public.stg_retail_sales
        WHERE transaction_id IS NULL OR sale_date IS NULL
           OR customer_id IS NULL OR btrim(customer_id) = ''
           OR gender IS NULL OR btrim(gender) = ''
           OR age IS NULL OR age < 0
           OR product_category IS NULL OR btrim(product_category) = ''
           OR quantity IS NULL OR quantity <= 0
           OR price_per_unit IS NULL OR price_per_unit < 0
           OR total_amount IS NULL OR total_amount <> quantity * price_per_unit
    ) THEN
        RAISE EXCEPTION 'Invalid staging records; review source data.';
    END IF;
    IF EXISTS (
        SELECT transaction_id FROM public.stg_retail_sales
        GROUP BY transaction_id HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Duplicate transaction_id; expected one row per transaction.';
    END IF;
    IF EXISTS (
        SELECT customer_id FROM public.stg_retail_sales
        GROUP BY customer_id HAVING COUNT(DISTINCT (gender, age)) > 1
    ) THEN
        RAISE EXCEPTION 'Conflicting customer attributes; define a history policy first.';
    END IF;
END $$;

CREATE TABLE public.dim_customer (
    customer_key SERIAL PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL UNIQUE,
    gender VARCHAR(20) NOT NULL,
    age INTEGER NOT NULL CHECK (age >= 0)
);

INSERT INTO public.dim_customer (customer_id, gender, age)
SELECT DISTINCT customer_id, gender, age
FROM public.stg_retail_sales
ORDER BY customer_id;
