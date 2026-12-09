# Retail Sales Data Warehouse

An end-to-end portfolio project for retail sales analytics using PostgreSQL, SQL and dimensional modeling, with a Power BI reporting layer in development.

## Project status

- Development warehouse: loaded and validated; continuous date dimension implemented.
- SQL build scripts and documentation: refactored for a clean build; fresh PostgreSQL execution pending.
- Power BI: semantic model and reports planned; implementation and testing pending.

## Business objective

Analyze sales performance by product category, customer demographics and calendar period. Reconcile key performance indicators between the source dataset, SQL analytical layer and the planned Power BI semantic model.

## Architecture

```mermaid
flowchart LR
    A[CSV] --> B[Staging]
    B --> C[PostgreSQL star schema]
    C --> D[SQL analytics and quality checks]
    C --> E[Power BI - planned]
```

The star schema consists of `fact_sales`, `dim_customer`, `dim_product` and `dim_date`. The fact grain is one row per source transaction. `vw_sales_analysis` provides an analytical SQL view. The Power BI model will use the four dimensional tables directly.

- [Star schema](docs/star_schema.md) · [Architecture](docs/architecture.md) · [Data dictionary](docs/data_dictionary.md)
- [Data quality](docs/data_quality.md) · [Power BI implementation](powerbi/README.md) · [DAX measures](docs/dax_measures.md)

## Dataset and verified business metrics

Source file: `data/retail_sales_dataset.csv` (1,000 rows, nine columns). Original publisher and license were not supplied; verify source and redistribution rights before public release. No currency is specified.

| KPI | Value |
|---|---:|
| Total Sales | 456,000.00 |
| Total Transactions | 1,000 |
| Total Units Sold | 2,514 |
| Average Order Value | 456.00 |
| Unique Customers | 1,000 |
| Product Categories | 3 |

### Revenue by category

| Category | Transactions | Units | Revenue |
|---|---:|---:|---:|
| Electronics | 342 | 849 | 156,905.00 |
| Clothing | 351 | 894 | 155,580.00 |
| Beauty | 307 | 771 | 143,515.00 |

Electronics leads revenue, while Clothing leads units sold. The observed transaction range is January 1, 2023 to January 1, 2024. The date dimension covers both full calendar years (731 days); January 2024 is partial. No geographic, margin or retention analysis is supported by the source.

## Technologies

PostgreSQL · SQL · dimensional modeling · data quality · Power BI / DAX (reporting in development) · Git / GitHub

## Reproduce the warehouse

Use PostgreSQL and pgAdmin or the `psql` command-line client. **Create a new empty database** (e.g. `retail_sales_dw_test`). Do not run the creation scripts over the existing development database. The scripts implement a one-time full load, not an incremental migration.

### Option A — pgAdmin

1. Connect Query Tool to the new database. Execute `sql/01_staging_table.sql`.
2. Refresh the Tables tree and right-click `public.stg_retail_sales` > Import/Export Data. Choose Import, the supplied CSV, format CSV, header enabled, comma delimiter, UTF-8 encoding. All nine columns must be selected in table order. If the database server cannot access the file path, use the local psql client option below instead.
3. Confirm `SELECT COUNT(*) FROM public.stg_retail_sales;` returns 1,000.
4. Execute `02_dim_customer.sql`, `03_dim_product.sql`, `04_dim_date.sql`, `05_fact_sales.sql`, `06_views.sql` in that order, in the new database.
5. Execute `08_data_validation.sql` (check Messages for the PASS notice). Run its individual SELECT statements to inspect each result. Compare with the baseline above.
6. Execute `07_business_analysis.sql` to explore KPIs, categories, demographics and monthly performance.

### Option B — psql (from repository root)

```bash
psql -h localhost -U postgres -d retail_sales_dw_test -f sql/build_psql.sql
```

Adjust host/user/database to your environment. The test database must exist and be empty. The script imports the CSV locally using `\copy`, wraps the build and validation in a transaction, and stops on errors. It is not a pgAdmin Query Tool script. If `psql` is not on PATH, use the pgAdmin option or the installed executable path.

Expected clean-build table counts: staging 1,000; customer 1,000; product 3; date 731; fact 1,000; view 1,000. New surrogate key values may differ from the original database without affecting analytical results.

## Validation evidence

The following screenshots are from the existing development warehouse, not the fresh-build test.

![Business KPIs](screenshots/02_business_kpis.png)

![Continuous calendar](screenshots/04_calendar_after.png)

![Sales unchanged after calendar expansion](screenshots/05_sales_after.png)

## Repository structure

```text
├── data/           # Source CSV
├── sql/            # 01–08 scripts and psql build entry point
├── docs/           # Architecture, schema, dictionary, quality, DAX plan
├── screenshots/    # Actual PostgreSQL validation evidence
├── powerbi/        # Reporting implementation guide; final PBIX pending
├── .gitignore
└── README.md
```

## Author

Agustín Ceriati
