-- 04 | Continuous date dimension spanning full source calendar years.
-- Integer surrogate keys are technical identifiers, not date values.
CREATE TABLE public.dim_date (
    date_key SERIAL PRIMARY KEY,
    sale_date DATE NOT NULL UNIQUE,
    year INTEGER NOT NULL,
    month INTEGER NOT NULL CHECK (month BETWEEN 1 AND 12),
    quarter INTEGER NOT NULL CHECK (quarter BETWEEN 1 AND 4),
    month_name VARCHAR(20) NOT NULL
);

WITH bounds AS (
    SELECT date_trunc('year', MIN(sale_date)::timestamp) AS first_day,
           date_trunc('year', MAX(sale_date)::timestamp)
               + INTERVAL '1 year' - INTERVAL '1 day' AS last_day
    FROM public.stg_retail_sales
)
INSERT INTO public.dim_date (sale_date, year, month, quarter, month_name)
SELECT g.day::date,
       EXTRACT(YEAR FROM g.day)::integer,
       EXTRACT(MONTH FROM g.day)::integer,
       EXTRACT(QUARTER FROM g.day)::integer,
       TO_CHAR(g.day, 'FMMonth')
FROM bounds b
CROSS JOIN LATERAL generate_series(b.first_day, b.last_day, INTERVAL '1 day') AS g(day)
ORDER BY g.day;
