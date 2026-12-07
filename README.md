# Retail Sales Data Warehouse

## Overview

This project demonstrates the design and implementation of a Retail Sales Data Warehouse using PostgreSQL and dimensional modeling principles.

The solution follows a Star Schema architecture composed of dimension tables and a sales fact table, enabling business-oriented analysis across products, customers, regions, and dates.

## Dataset

The project uses the retail_sales_dataset.csv file containing transaction-level retail sales data.

Main fields:

- Transaction ID
- Date
- Customer ID
- Gender
- Age
- Product Category
- Quantity
- Price per Unit
- Total Amount

## Technologies Used

- PostgreSQL
- SQL
- Data Warehousing
- Dimensional Modeling
- Star Schema Design

## Data Model

### Dimension Tables

- dim_product
- dim_customer
- dim_region
- dim_date

### Fact Table

- fact_sales

## Analytical Queries

The project includes analytical SQL queries such as:

- Revenue by Product
- Revenue by Country
- Total Sales
- Units Sold by Product
- Sales Detail View

## Project Structure

```text
Retail Sales Data Warehouse
│
├── data
├── docs
├── powerbi
├── screenshots
├── sql
└── README.md
```

## Project Screenshots

### Product Dimension

![dim_product](screenshots/dim_product.png)

### Fact Sales

![fact_sales](screenshots/fact_sales.png)

### Sales Analysis Query

![final_join_query](screenshots/final_join_query.png)

## Future Enhancements

- Load full retail dataset into PostgreSQL
- ETL process development
- Power BI Dashboard
- Advanced Sales Analytics
- Time-Series Analysis

## Author

Agustín Ceriati