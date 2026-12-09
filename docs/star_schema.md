# Star Schema

The grain of `fact_sales` is one row per source transaction (one category per transaction in this dataset).

```mermaid
erDiagram
    dim_customer ||--o{ fact_sales : customer_key
    dim_product ||--o{ fact_sales : product_key
    dim_date ||--o{ fact_sales : date_key
    dim_customer {
        int customer_key PK
        varchar customer_id UK
        varchar gender
        int age
    }
    dim_product {
        int product_key PK
        varchar product_category UK
    }
    dim_date {
        int date_key PK
        date sale_date UK
        int year
        int month
        int quarter
        varchar month_name
    }
    fact_sales {
        int sales_key PK
        int transaction_id UK
        int customer_key FK
        int product_key FK
        int date_key FK
        int quantity
        numeric price_per_unit
        numeric total_amount
    }
```

PK = primary key, FK = foreign key, UK = unique business key. The diagram describes the revised clean-build scripts. Existing surrogate key values can differ and must not be used as chronological or business identifiers. There is no region or SKU dimension in this source. Customer demographics are a single snapshot, not a historical SCD.
