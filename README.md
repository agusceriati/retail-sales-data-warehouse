
# Retail Sales Data Warehouse

An end-to-end Data Warehousing and Business Intelligence portfolio project built with PostgreSQL, SQL, dimensional modeling, DAX, and Power BI.

This project demonstrates the complete data lifecycle, from raw transactional data ingestion and transformation to dimensional modeling, data quality validation, analytical queries, and interactive business reporting.

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-336791?style=flat&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Analytics-326BA6)
![Power BI](https://img.shields.io/badge/Power_BI-F2C811?style=flat&logo=powerbi&logoColor=black)
![DAX](https://img.shields.io/badge/DAX-Data_Modeling-13263E)
![Development](https://img.shields.io/badge/Development-Completed-success)
![Validation](https://img.shields.io/badge/SQL_Validation-Passed-success)

---

## Dashboard Preview

### Executive Overview

An interactive executive report designed to monitor overall sales performance, key business indicators, monthly sales trends, and product category performance.

![Executive Overview](screenshots/powerbi_executive_overview.png)

### Product & Customer Insights

A detailed analytical report focused on product performance, sales distribution, customer demographics, and category-level business metrics.

![Product and Customer Insights](screenshots/powerbi_product_customer_insights.png)

---

## Project Status

| Component | Status |
|---|---|
| PostgreSQL Data Warehouse | Completed |
| ETL and Data Transformation | Completed |
| Dimensional Modeling | Completed |
| SQL Analytics | Completed |
| Data Quality Validation | Passed |
| Clean Database Reproducibility | Passed |
| Power BI Semantic Model | Implemented |
| DAX Business Measures | Implemented |
| Executive Overview | Completed |
| Product & Customer Insights | Completed |
| Report Filter Testing | Completed |
| Technical Documentation | Completed |

## Business Objective

The objective of this project is to transform retail transactional data into reliable and structured business information that supports data-driven decision-making.

The solution addresses the following business questions:

- What is the overall sales performance?
- Which product categories generate the highest revenue?
- Which categories achieve the highest sales volume?
- How does sales performance evolve over time?
- Which customer demographics generate the most revenue?
- What is the average transaction value?
- How do business indicators change across different customer and product segments?

## Project Architecture

The architecture separates data ingestion, transformation, dimensional storage, analytical processing, and business intelligence reporting.

```mermaid
flowchart LR
    A[CSV Dataset] --> B[Staging Table]
    B --> C[PostgreSQL Data Warehouse]
    C --> D[SQL Analytics]
    C --> E[Data Quality Validation]
    C --> F[Power BI Semantic Model]
    F --> G[DAX Measures]
    G --> H[Executive Overview]
    G --> I[Product and Customer Insights]
```

### Data Pipeline

1. Source data ingestion from a CSV dataset.
2. Loading transactional records into the staging table.
3. Transformation into dimensional tables.
4. Loading the central fact table.
5. Creation of an analytical SQL view.
6. Execution of data quality and integrity checks.
7. Connection to PostgreSQL from Power BI.
8. Semantic modeling and DAX measure development.
9. Interactive business intelligence reporting.

## Dimensional Data Model

The data warehouse implements a Star Schema architecture consisting of one central fact table and three dimension tables.

### Fact Table

- `fact_sales`: Transaction-level retail sales records.

### Dimension Tables

- `dim_customer`: Customer identifiers and demographic attributes.
- `dim_product`: Product category information.
- `dim_date`: Continuous calendar dimension.

### Analytical View

- `vw_sales_analysis`: Consolidated analytical view for SQL-based business reporting.

The fact grain is one row per source transaction.

Surrogate keys, primary keys, and foreign key constraints support dimensional relationships and referential integrity.

```mermaid
erDiagram
    DIM_CUSTOMER ||--o{ FACT_SALES : customer_key
    DIM_PRODUCT ||--o{ FACT_SALES : product_key
    DIM_DATE ||--o{ FACT_SALES : date_key

    DIM_CUSTOMER {
        int customer_key PK
        string customer_id
        string gender
        int age
    }

    DIM_PRODUCT {
        int product_key PK
        string product_category
    }

    DIM_DATE {
        int date_key PK
        date sale_date
        int year
        int month
        int quarter
        string month_name
    }

    FACT_SALES {
        int sales_key PK
        int transaction_id
        int customer_key FK
        int product_key FK
        int date_key FK
        int quantity
        decimal price_per_unit
        decimal total_amount
    }
```

## Power BI Semantic Model

The Power BI reporting layer connects directly to the four dimensional warehouse tables in PostgreSQL.

The semantic model implements:

- One-to-many relationships.
- Single-direction filtering from dimensions to the fact table.
- Centralized DAX business measures.
- Calculated columns for monthly and demographic analysis.
- Interactive report filters.

![Power BI Semantic Model](screenshots/powerbi_star_schema.png)

## Dataset

The project uses a retail sales dataset containing 1,000 transactional records and nine source attributes.

### Source Fields

- Transaction ID
- Date
- Customer ID
- Gender
- Age
- Product Category
- Quantity
- Price per Unit
- Total Amount

Expected local source file:

`data/retail_sales_dataset.csv`

The original dataset was published by Mohammad Talib on Kaggle under the CC0 1.0 Universal (Public Domain) license.

The dataset contains synthetic retail transaction data.

- [Original Dataset](https://www.kaggle.com/datasets/mohammadtalib786/retail-sales-dataset)
- [Dataset License and Attribution](data/README.md)

## Key Performance Indicators

The following business indicators were calculated in SQL and implemented in Power BI using DAX.

| KPI | Result |
|---|---:|
| Total Sales | 456,000.00 |
| Total Transactions | 1,000 |
| Total Units Sold | 2,514 |
| Average Order Value | 456.00 |
| Average Selling Price | 181.38 |
| Unique Customers | 1,000 |
| Product Categories | 3 |

### Revenue by Product Category

| Category | Transactions | Units Sold | Revenue | Revenue Share |
|---|---:|---:|---:|---:|
| Electronics | 342 | 849 | 156,905.00 | 34.41% |
| Clothing | 351 | 894 | 155,580.00 | 34.12% |
| Beauty | 307 | 771 | 143,515.00 | 31.47% |
| Total | 1,000 | 2,514 | 456,000.00 | 100.00% |

## Business Insights

### Product Performance

- Electronics generated the highest revenue, totaling 156,905.
- Clothing achieved the highest sales volume, with 894 units sold.
- Beauty recorded the highest average order value at 467.48.
- Revenue distribution was relatively balanced across the three product categories.

### Customer Demographics

| Age Group | Total Sales |
|---|---:|
| 18–24 | 74,650 |
| 25–34 | 97,090 |
| 35–44 | 96,835 |
| 45–54 | 97,235 |
| 55+ | 90,190 |

Customers aged 45–54 generated the highest sales revenue, although the 25–34 and 35–44 segments produced similar results.

### Sales by Gender

| Gender | Total Sales |
|---|---:|
| Female | 232,840 |
| Male | 223,160 |

### Sales Trends

- May 2023 recorded the highest monthly sales.
- Sales performance varied throughout the observed reporting period.
- January 2024 contains only one day of transactional data and should not be interpreted as a complete reporting month.

## Power BI Reporting

The reporting layer contains two interactive report pages.

### Page 1 — Executive Overview

- Total Sales
- Total Transactions
- Total Units Sold
- Average Order Value
- Average Selling Price
- Unique Customers
- Monthly Sales Trend
- Sales by Product Category
- Interactive Year, Product Category, and Gender slicers

### Page 2 — Product & Customer Insights

- Sales Distribution by Category
- Units Sold by Category
- Sales by Age Group
- Sales by Gender
- Category Performance Summary
- Interactive Year, Product Category, and Gender slicers

Both pages share a consistent corporate visual identity and reuse the same dimensional semantic model.

## DAX Measures

Six explicit DAX measures support the analytical reporting layer:

| Measure | Business Definition |
|---|---|
| Total Sales | Sum of transaction sales amounts |
| Total Transactions | Distinct count of transaction identifiers |
| Total Units Sold | Sum of quantities sold |
| Average Order Value | Total sales divided by total transactions |
| Average Selling Price | Total sales divided by total units sold |
| Unique Customers | Distinct count of customer keys in the fact table |

Additional calculated columns:

- `Month Start`: Supports chronological monthly reporting.
- `Age Group`: Groups customers into demographic age segments.

See the [DAX documentation](docs/dax_measures.md) for implementation details.

## Data Quality and Reproducibility

The data warehouse was successfully rebuilt from scratch in a separate PostgreSQL 18 database named `retail_sales_dw_test`, using the SQL scripts and ingestion procedure documented in this repository.

### Validation Checks

- Source and target record count reconciliation.
- Transaction uniqueness.
- Referential integrity.
- Transaction amount consistency.
- Null-field validation.
- Calendar continuity.
- Business KPI reconciliation.
- Clean database reproducibility testing.

### Validation Results

| Database Object | Expected Rows | Actual Rows | Status |
|---|---:|---:|---|
| stg_retail_sales | 1,000 | 1,000 | PASS |
| dim_customer | 1,000 | 1,000 | PASS |
| dim_product | 3 | 3 | PASS |
| dim_date | 731 | 731 | PASS |
| fact_sales | 1,000 | 1,000 | PASS |
| vw_sales_analysis | 1,000 | 1,000 | PASS |

**SQL validation status: PASSED**

The date dimension contains 731 unique and continuous calendar dates covering the complete 2023 and 2024 calendar years.

### Validation Evidence

#### Business KPI Validation

![Business KPI Validation](screenshots/02_business_kpis.png)

#### Continuous Calendar Dimension

![Continuous Calendar](screenshots/04_calendar_after.png)

#### Sales Reconciliation

![Sales Reconciliation](screenshots/05_sales_after.png)

#### Clean Database Reproducibility Test

![Reproducibility Test](screenshots/06_reproducibility_test.png)

Additional development and validation evidence is available in the [screenshots directory](screenshots/README.md).

## Technologies Used

| Technology | Purpose |
|---|---|
| PostgreSQL | Relational database and data warehouse |
| SQL | Data transformation, validation, and analytics |
| pgAdmin | Database administration and query execution |
| Power BI Desktop | Interactive business intelligence reporting |
| DAX | Business measures and calculated columns |
| Dimensional Modeling | Star Schema architecture |
| Git | Version control |
| GitHub | Source code and portfolio documentation |
| Visual Studio Code | Development environment |

## Repository Structure

```text
retail-sales-data-warehouse/
├── data/
│   ├── retail_sales_dataset.csv
│   └── README.md
├── powerbi/
│   ├── Retail Sales Dashboard.pbix
│   └── README.md
├── docs/
│   ├── architecture.md
│   ├── data_dictionary.md
│   ├── data_quality.md
│   ├── dax_measures.md
│   └── star_schema.md
├── powerbi/
│   └── README.md
├── screenshots/
│   ├── 01_row_counts_before.png
│   ├── 02_business_kpis.png
│   ├── 03_amount_integrity.png
│   ├── 04_calendar_after.png
│   ├── 05_sales_after.png
│   ├── 06_reproducibility_test.png
│   ├── powerbi_executive_overview.png
│   ├── powerbi_product_customer_insights.png
│   ├── powerbi_star_schema.png
│   └── README.md
├── sql/
│   ├── 01_staging_table.sql
│   ├── 02_dim_customer.sql
│   ├── 03_dim_product.sql
│   ├── 04_dim_date.sql
│   ├── 05_fact_sales.sql
│   ├── 06_views.sql
│   ├── 07_business_analysis.sql
│   ├── 08_data_validation.sql
│   └── build_psql.sql
├── .gitignore
└── README.md
```

The Power BI report is available in the `powerbi/` directory as `Retail Sales Dashboard.pbix`.

The source dataset is distributed under the CC0 1.0 Universal license.

## Reproduce the Project

### Prerequisites

- PostgreSQL
- pgAdmin or psql
- Power BI Desktop
- Access to the original retail sales dataset

Create a new empty PostgreSQL database before executing the warehouse creation scripts.

The scripts implement a one-time full load rather than an incremental migration.

### Option A — pgAdmin

1. Connect Query Tool to the new database.
2. Execute `sql/01_staging_table.sql`.
3. Import the source CSV into `public.stg_retail_sales`.
4. Configure CSV format, header enabled, comma delimiter, and UTF-8 encoding.
5. Confirm that the staging table contains 1,000 rows.
6. Execute scripts 02 through 06 in sequence.
7. Execute `sql/08_data_validation.sql`.
8. Confirm the validation PASS notice.
9. Execute `sql/07_business_analysis.sql` to explore the analytical results.

### Option B — psql

From the repository root, execute:

```bash
psql -h localhost -U postgres -d retail_sales_dw_test -f sql/build_psql.sql
```

Adjust the host, username, and database name according to your local environment.

The target database must exist and be empty.

The build script imports the CSV locally using `\copy`, wraps the build and validation in a transaction, and stops on errors.

The source CSV must be available in the expected repository location.

### Power BI Setup

1. Complete the PostgreSQL warehouse build.
2. Open Power BI Desktop.
3. Open the PBIX report if available, or recreate the semantic model using the documented implementation.
4. Configure the PostgreSQL server and database connection.
5. Authenticate using local database credentials.
6. Refresh the data.
7. Validate the Power BI indicators against the SQL analytical results.
8. Explore the interactive report pages.

See the [Power BI implementation guide](powerbi/README.md) for additional details.

## Technical Documentation

- [Project Architecture](docs/architecture.md)
- [Star Schema](docs/star_schema.md)
- [Data Dictionary](docs/data_dictionary.md)
- [Data Quality](docs/data_quality.md)
- [DAX Measures](docs/dax_measures.md)
- [Power BI Implementation](powerbi/README.md)
- [Validation and Visual Evidence](screenshots/README.md)

## Dataset Limitations

- The dataset contains 1,000 retail transactions.
- The observed transaction range is January 1, 2023, to January 1, 2024.
- January 2024 contains partial data.
- Each customer has one recorded transaction, limiting retention and repeat purchase analysis.
- The source does not include geographic information, costs, profit margins, or currency metadata.
- The original dataset publisher and redistribution license require verification.

## Skills Demonstrated

- Data Warehousing
- ETL and Data Transformation
- SQL Analytics
- PostgreSQL
- Dimensional Modeling
- Star Schema Design
- Data Quality and Validation
- Semantic Modeling
- DAX
- Power BI
- Business Intelligence
- Data Visualization
- Business Performance Analysis
- Technical Documentation
- Version Control

## Author

**Agustín Ceriati**

Personal portfolio project focused on Data Analytics, Business Intelligence, SQL, and Data Warehousing.

[GitHub Profile](https://github.com/agusceriati)

---

Developed as an end-to-end personal portfolio project.

