
# DAX Measures and Calculated Columns

## Overview

This document describes the DAX implementation used in the Retail Sales Analytics Power BI report.

The reporting layer includes six core business measures and two calculated columns that support sales performance analysis, product category reporting, monthly trends, and customer demographic segmentation.

Core measures are organized within the `fact_sales` table.

## Implemented Business Measures

### Total Sales

Calculates the total transaction sales amount.

```dax
Total Sales =
SUM(fact_sales[total_amount])
```

### Total Transactions

Calculates the number of distinct transactions within the current filter context.

```dax
Total Transactions =
DISTINCTCOUNT(fact_sales[transaction_id])
```

### Total Units Sold

Calculates the total quantity of products sold.

```dax
Total Units Sold =
SUM(fact_sales[quantity])
```

### Average Order Value

Calculates the average sales amount per transaction.

```dax
Average Order Value =
DIVIDE(
    [Total Sales],
    [Total Transactions]
)
```

### Average Selling Price

Calculates the weighted average selling price per unit.

```dax
Average Selling Price =
DIVIDE(
    [Total Sales],
    [Total Units Sold]
)
```

### Unique Customers

Calculates the number of distinct customers represented in the fact table within the current filter context.

```dax
Unique Customers =
DISTINCTCOUNT(fact_sales[customer_key])
```

Using customer keys from the fact table allows the measure to respond to product category, date, and customer filters.

## Calculated Columns

### Month Start

Table: `dim_date`

Groups calendar dates by their corresponding month for chronological monthly sales reporting.

```dax
Month Start =
DATE(
    YEAR(dim_date[sale_date]),
    MONTH(dim_date[sale_date]),
    1
)
```

Recommended configuration:

| Property | Value |
|---|---|
| Data Type | Date |
| Format | yyyy-MM |
| Summarization | Do not summarize |

This column is used in the Monthly Sales Trend visualization.

### Age Group

Table: `dim_customer`

Classifies customers into demographic age segments.

```dax
Age Group =
SWITCH(
    TRUE(),
    dim_customer[age] < 25, "18-24",
    dim_customer[age] < 35, "25-34",
    dim_customer[age] < 45, "35-44",
    dim_customer[age] < 55, "45-54",
    "55+"
)
```

The resulting groups are:

| Age Group | Age Range |
|---|---|
| 18-24 | 18 to 24 |
| 25-34 | 25 to 34 |
| 35-44 | 35 to 44 |
| 45-54 | 45 to 54 |
| 55+ | 55 and older |

The implementation assumes the valid adult ages present in the current source dataset. Additional handling for missing values and customers under 18 would be required for a broader production dataset.

## Measure Formatting

| Measure | Recommended Format |
|---|---|
| Total Sales | #,##0 |
| Total Transactions | #,##0 |
| Total Units Sold | #,##0 |
| Average Order Value | #,##0.00 |
| Average Selling Price | #,##0.00 |
| Unique Customers | #,##0 |

Thousands separators and decimal symbols depend on the regional settings of Power BI.

No currency symbol is assigned because the source dataset does not specify a currency.

## Filter Context

The semantic model uses single-direction relationships from the dimension tables to the central fact table.

The implemented measures respond to filters from:

- dim_date
- dim_product
- dim_customer

Report slicers allow users to analyze business performance by year, product category, and gender.

## KPI Validation

The following values represent the expected results without report filters.

| Measure | SQL Baseline | Power BI Result |
|---|---:|---:|
| Total Sales | 456,000.00 | 456,000.00 |
| Total Transactions | 1,000 | 1,000 |
| Total Units Sold | 2,514 | 2,514 |
| Average Order Value | 456.00 | 456.00 |
| Average Selling Price | 181.38 | 181.38 |
| Unique Customers | 1,000 | 1,000 |

The core Power BI report KPIs match the established SQL analytical baseline.

## Category-Level Validation

| Category | Sales | Transactions | Units | Average Order Value |
|---|---:|---:|---:|---:|
| Electronics | 156,905 | 342 | 849 | 458.79 |
| Clothing | 155,580 | 351 | 894 | 443.25 |
| Beauty | 143,515 | 307 | 771 | 467.48 |
| Total | 456,000 | 1,000 | 2,514 | 456.00 |

## Customer Demographic Results

### Sales by Age Group

| Age Group | Total Sales |
|---|---:|
| 18-24 | 74,650 |
| 25-34 | 97,090 |
| 35-44 | 96,835 |
| 45-54 | 97,235 |
| 55+ | 90,190 |
| Total | 456,000 |

### Sales by Gender

| Gender | Total Sales |
|---|---:|
| Female | 232,840 |
| Male | 223,160 |
| Total | 456,000 |

## Optional Advanced DAX Extensions

The following measures are retained as possible future enhancements.

They are not part of the confirmed implementation of the current dashboard and should not be considered tested.

### Revenue Share %

```dax
Revenue Share % =
DIVIDE(
    [Total Sales],
    CALCULATE(
        [Total Sales],
        REMOVEFILTERS(dim_product)
    )
)
```

Calculates revenue share across all product categories while preserving date and customer filter context.

The denominator is not restricted by a product category slicer.

The current report uses the native percentage-of-total functionality of the donut chart.

### Sales YTD

```dax
Sales YTD =
TOTALYTD(
    [Total Sales],
    dim_date[sale_date]
)
```

Calculates cumulative sales within the current calendar year.

### Previous Month Sales

```dax
Previous Month Sales =
CALCULATE(
    [Total Sales],
    DATEADD(dim_date[sale_date], -1, MONTH)
)
```

Calculates sales for the previous month within the applicable date context.

### Month-over-Month Growth

```dax
MoM Growth % =
VAR StartDate = MIN(dim_date[sale_date])
VAR EndDate = MAX(dim_date[sale_date])
VAR MonthStart =
    DATE(YEAR(StartDate), MONTH(StartDate), 1)
VAR FirstFactDate =
    MINX(
        ALL(fact_sales),
        RELATED(dim_date[sale_date])
    )
VAR LastFactDate =
    MAXX(
        ALL(fact_sales),
        RELATED(dim_date[sale_date])
    )
VAR IsFullMonth =
    StartDate = MonthStart
        && EndDate = EOMONTH(MonthStart, 0)
        && COUNTROWS(
            VALUES(dim_date[sale_date])
        ) = DAY(EndDate)
RETURN
    IF(
        IsFullMonth
            && EDATE(MonthStart, -1) >= FirstFactDate
            && EndDate <= LastFactDate,
        DIVIDE(
            [Total Sales] - [Previous Month Sales],
            [Previous Month Sales]
        )
    )
```

This proposed measure is intended for complete calendar-month contexts.

It requires additional testing before production use.

## Time Intelligence Considerations

Advanced time intelligence measures require an appropriate date table configuration and an active relationship between dim_date and fact_sales.

The continuous date dimension covers the full 2023 and 2024 calendar years.

However, the transactional dataset only covers January 1, 2023, through January 1, 2024.

Calendar continuity does not imply transactional data coverage.

January 2024 must not be treated as a complete reporting month for month-over-month comparisons.

## Regional Configuration

Power BI regional settings may require semicolons instead of commas as DAX argument separators.

## Validation Evidence

- [Executive Overview](../screenshots/powerbi_executive_overview.png)
- [Product and Customer Insights](../screenshots/powerbi_product_customer_insights.png)
- [Power BI Semantic Model](../screenshots/powerbi_star_schema.png)
- [SQL Business Analysis](../sql/07_business_analysis.sql)
- [SQL Data Validation](../sql/08_data_validation.sql)

## Author

Agustín Ceriati
