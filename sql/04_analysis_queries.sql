SELECT
    p.product_name,
    c.customer_name,
    r.country,
    d.full_date,
    f.sales_amount,
    f.quantity
FROM fact_sales f
INNER JOIN dim_product p
    ON f.product_key = p.product_key
INNER JOIN dim_customer c
    ON f.customer_key = c.customer_key
INNER JOIN dim_region r
    ON f.region_key = r.region_key
INNER JOIN dim_date d
    ON f.date_key = d.date_key;


SELECT
    p.product_name,
    SUM(f.sales_amount) AS revenue
FROM fact_sales f
JOIN dim_product p
ON f.product_key = p.product_key
GROUP BY p.product_name;

-- Revenue by Country

SELECT
    r.country,
    SUM(f.sales_amount) AS revenue
FROM fact_sales f
JOIN dim_region r
    ON f.region_key = r.region_key
GROUP BY r.country;


-- Units Sold by Product

SELECT
    p.product_name,
    SUM(f.quantity) AS units_sold
FROM fact_sales f
JOIN dim_product p
    ON f.product_key = p.product_key
GROUP BY p.product_name;


-- Total Sales

SELECT
    SUM(sales_amount) AS total_sales
FROM fact_sales;