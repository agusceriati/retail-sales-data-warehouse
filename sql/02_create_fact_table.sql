CREATE TABLE fact_sales (
    sales_key INTEGER PRIMARY KEY,
    product_key INTEGER,
    customer_key INTEGER,
    region_key INTEGER,
    date_key INTEGER,
    sales_amount NUMERIC(10,2),
    quantity INTEGER,

    FOREIGN KEY (product_key)
        REFERENCES dim_product(product_key),

    FOREIGN KEY (customer_key)
        REFERENCES dim_customer(customer_key),

    FOREIGN KEY (region_key)
        REFERENCES dim_region(region_key),

    FOREIGN KEY (date_key)
        REFERENCES dim_date(date_key)
);