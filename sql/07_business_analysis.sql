-- 07 | Business analytics (read-only)

-- Executive KPIs. Transaction count, not row count, defines order volume.
SELECT SUM(total_amount) AS total_sales,
       COUNT(DISTINCT transaction_id) AS total_transactions,
       SUM(quantity) AS total_units_sold,
       COUNT(DISTINCT customer_key) AS unique_customers,
       ROUND(SUM(total_amount) / NULLIF(COUNT(DISTINCT transaction_id), 0), 2) AS average_order_value,
       ROUND(SUM(total_amount) / NULLIF(SUM(quantity), 0), 2) AS average_selling_price
FROM public.fact_sales;

-- Category performance, sales contribution and rank.
WITH category_sales AS (
    SELECT p.product_category, SUM(f.total_amount) AS revenue,
           SUM(f.quantity) AS units_sold,
           COUNT(DISTINCT f.transaction_id) AS transactions
    FROM public.fact_sales f
    JOIN public.dim_product p ON p.product_key = f.product_key
    GROUP BY p.product_category
)
SELECT *, ROUND(100 * revenue / NULLIF(SUM(revenue) OVER (), 0), 2) AS revenue_share_pct,
       DENSE_RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM category_sales
ORDER BY revenue_rank, product_category;

-- Revenue by gender.
SELECT gender, SUM(total_amount) AS revenue,
       COUNT(DISTINCT transaction_id) AS transactions
FROM public.vw_sales_analysis
GROUP BY gender ORDER BY revenue DESC;

-- Age segmentation (explicit handling of missing ages and minors).
WITH segments AS (
    SELECT CASE WHEN age IS NULL THEN 'Unknown'
                WHEN age < 18 THEN 'Under 18'
                WHEN age < 25 THEN '18-24'
                WHEN age < 35 THEN '25-34'
                WHEN age < 45 THEN '35-44'
                WHEN age < 55 THEN '45-54'
                ELSE '55+' END AS age_group,
           transaction_id, total_amount
    FROM public.vw_sales_analysis
)
SELECT age_group, SUM(total_amount) AS revenue,
       COUNT(DISTINCT transaction_id) AS transactions,
       ROUND(SUM(total_amount) / NULLIF(COUNT(DISTINCT transaction_id), 0), 2) AS average_order_value
FROM segments GROUP BY age_group ORDER BY age_group;

-- Monthly revenue, cumulative revenue, and MoM for months inside observed bounds.
-- Do not interpret months outside observed bounds as zero sales.
-- A partial boundary month is reported, but its MoM comparison is suppressed.
WITH bounds AS (
    SELECT MIN(sale_date) AS first_day, MAX(sale_date) AS last_day
    FROM public.vw_sales_analysis
), monthly AS (
    SELECT date_trunc('month', d.sale_date::timestamp)::date AS month_start,
           COALESCE(SUM(f.total_amount), 0) AS revenue
    FROM public.dim_date d CROSS JOIN bounds b
    LEFT JOIN public.fact_sales f ON f.date_key = d.date_key
    WHERE d.sale_date BETWEEN b.first_day AND b.last_day
    GROUP BY 1
), series AS (
    SELECT m.*, (m.month_start >= b.first_day AND
           (m.month_start + INTERVAL '1 month' - INTERVAL '1 day')::date <= b.last_day) AS within_observed_bounds
    FROM monthly m CROSS JOIN bounds b
), metrics AS (
    SELECT *, LAG(revenue) OVER (ORDER BY month_start) AS previous_month_revenue,
           LAG(within_observed_bounds) OVER (ORDER BY month_start) AS previous_month_in_bounds,
           SUM(revenue) OVER (ORDER BY month_start ROWS UNBOUNDED PRECEDING) AS cumulative_revenue
    FROM series
)
SELECT month_start, revenue, within_observed_bounds, previous_month_revenue,
       CASE WHEN within_observed_bounds AND previous_month_in_bounds
            THEN ROUND(100 * (revenue - previous_month_revenue) / NULLIF(previous_month_revenue, 0), 2)
       END AS mom_growth_pct,
       cumulative_revenue
FROM metrics ORDER BY month_start;
