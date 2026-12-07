# Star Schema

The project follows a dimensional model using a Star Schema architecture.

```text
                dim_product
                     |
                     |
dim_customer ---- fact_sales ---- dim_region
                     |
                     |
                 dim_date
```

Fact Table:
- fact_sales

Dimension Tables:
- dim_product
- dim_customer
- dim_region
- dim_date