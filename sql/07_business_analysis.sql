SELECT
    p.product_category,
    SUM(f.total_amount) revenue
FROM fact_sales f
JOIN dim_product p
    ON f.product_key = p.product_key
GROUP BY p.product_category
ORDER BY revenue DESC;

SELECT
    c.gender,
    SUM(f.total_amount) revenue
FROM fact_sales f
JOIN dim_customer c
    ON f.customer_key = c.customer_key
GROUP BY c.gender;

SELECT
    d.year,
    d.month,
    SUM(f.total_amount) revenue
FROM fact_sales f
JOIN dim_date d
    ON f.date_key = d.date_key
GROUP BY d.year,d.month
ORDER BY d.year,d.month;

SELECT
    AVG(total_amount) avg_order_value
FROM fact_sales;

SELECT
CASE
    WHEN age < 25 THEN '18-24'
    WHEN age < 35 THEN '25-34'
    WHEN age < 45 THEN '35-44'
    WHEN age < 55 THEN '45-54'
    ELSE '55+'
END age_group,
SUM(total_amount) revenue
FROM vw_sales_analysis
GROUP BY age_group;