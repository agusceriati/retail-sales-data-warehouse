# Data Dictionary

Data types and constraints below describe the revised clean-build scripts, not a claim that every constraint already exists in the development database. CSV fields map positionally to `stg_retail_sales`.

## Staging: `stg_retail_sales`

| CSV field | SQL column | PostgreSQL type | Meaning |
|---|---|---|---|
| Transaction ID | transaction_id | INTEGER | Source transaction identifier |
| Date | sale_date | DATE | Transaction date |
| Customer ID | customer_id | VARCHAR(50) | Source customer identifier |
| Gender | gender | VARCHAR(20) | Recorded demographic attribute |
| Age | age | INTEGER | Recorded customer age |
| Product Category | product_category | VARCHAR(100) | Category, not SKU |
| Quantity | quantity | INTEGER | Units sold |
| Price per Unit | price_per_unit | NUMERIC(10,2) | Unit price |
| Total Amount | total_amount | NUMERIC(10,2) | Quantity multiplied by unit price |

Staging columns are nullable by design; the source validation step rejects invalid mandatory values before building dimensions.

## Dimensions

| Table | Column | Type | Constraint / meaning |
|---|---|---|---|
| dim_customer | customer_key | SERIAL | PK, surrogate key |
| dim_customer | customer_id | VARCHAR(50) | NOT NULL, UNIQUE, source identifier |
| dim_customer | gender | VARCHAR(20) | NOT NULL, recorded gender |
| dim_customer | age | INTEGER | NOT NULL, nonnegative age |
| dim_product | product_key | SERIAL | PK, surrogate key |
| dim_product | product_category | VARCHAR(100) | NOT NULL, UNIQUE, category |
| dim_date | date_key | SERIAL | PK, surrogate key |
| dim_date | sale_date | DATE | NOT NULL, UNIQUE, calendar day |
| dim_date | year | INTEGER | NOT NULL, calendar year |
| dim_date | month | INTEGER | NOT NULL, 1–12 |
| dim_date | quarter | INTEGER | NOT NULL, 1–4 |
| dim_date | month_name | VARCHAR(20) | NOT NULL, English month name |

## Fact: `fact_sales`

| Column | Type | Constraint / meaning |
|---|---|---|
| sales_key | SERIAL | PK, surrogate key |
| transaction_id | INTEGER | NOT NULL, UNIQUE, source transaction |
| customer_key | INTEGER | NOT NULL, FK to dim_customer |
| product_key | INTEGER | NOT NULL, FK to dim_product |
| date_key | INTEGER | NOT NULL, FK to dim_date |
| quantity | INTEGER | NOT NULL, greater than zero |
| price_per_unit | NUMERIC(10,2) | NOT NULL, nonnegative, nonadditive unit price |
| total_amount | NUMERIC(10,2) | NOT NULL, additive; equals quantity × unit price |

## Analytical view: `vw_sales_analysis`

One row per transaction, joining the fact to all three dimensions. Columns: transaction_id, product_category, gender, age, sale_date, year, month, month_name, quantity, price_per_unit, total_amount. The types inherit from the underlying tables. Use the fact customer_key for distinct customer counts.

Currency is not specified in the CSV. All monetary metrics are reported in source monetary units; no currency code is assumed.
