# DAX Measures — planned implementation

Create measures in `fact_sales` (or a dedicated measures table). Names and types match the revised model. These formulas are provided for implementation; they have not been run in Power BI Desktop.

```dax
Total Sales = SUM(fact_sales[total_amount])
```
```dax
Total Transactions = DISTINCTCOUNT(fact_sales[transaction_id])
```
```dax
Total Units Sold = SUM(fact_sales[quantity])
```
```dax
Average Order Value = DIVIDE([Total Sales], [Total Transactions])
```
```dax
Average Selling Price = DIVIDE([Total Sales], [Total Units Sold])
```
```dax
Unique Customers = DISTINCTCOUNT(fact_sales[customer_key])
```
```dax
Revenue Share % =
DIVIDE([Total Sales], CALCULATE([Total Sales], REMOVEFILTERS(dim_product)))
```
Revenue share uses all categories as denominator, preserving the date and customer context. A category slicer does not redefine the denominator.

```dax
Sales YTD = TOTALYTD([Total Sales], dim_date[sale_date])
```
```dax
Previous Month Sales =
CALCULATE([Total Sales], DATEADD(dim_date[sale_date], -1, MONTH))
```
```dax
MoM Growth % =
VAR StartDate = MIN(dim_date[sale_date])
VAR EndDate = MAX(dim_date[sale_date])
VAR MonthStart = DATE(YEAR(StartDate), MONTH(StartDate), 1)
VAR FirstFactDate = MINX(ALL(fact_sales), RELATED(dim_date[sale_date]))
VAR LastFactDate = MAXX(ALL(fact_sales), RELATED(dim_date[sale_date]))
VAR IsFullMonth = StartDate = MonthStart && EndDate = EOMONTH(MonthStart, 0)
    && COUNTROWS(VALUES(dim_date[sale_date])) = DAY(EndDate)
RETURN
IF(IsFullMonth && EDATE(MonthStart, -1) >= FirstFactDate && EndDate <= LastFactDate,
    DIVIDE([Total Sales] - [Previous Month Sales], [Previous Month Sales]))
```
Use MoM at month grain with complete calendar-month filters, not a total card or partial-month date range. For the supplied data, January 2024 is partial and must not show MoM growth. YTD/previous month measures require a marked date table with an active relationship. The existence of dates in the calendar is not proof of data coverage.

If your Power BI regional settings use semicolons as DAX argument separators, adapt the commas accordingly.

## Age segmentation (calculated column in dim_customer)

```dax
Age Group =
SWITCH(TRUE(),
    ISBLANK(dim_customer[age]), "Unknown",
    dim_customer[age] < 18, "Under 18",
    dim_customer[age] < 25, "18-24",
    dim_customer[age] < 35, "25-34",
    dim_customer[age] < 45, "35-44",
    dim_customer[age] < 55, "45-54",
    "55+"
)
```

## Validation baseline (no filters)

| Measure | Expected |
|---|---:|
| Total Sales | 456,000.00 |
| Total Transactions | 1,000 |
| Total Units Sold | 2,514 |
| Average Order Value | 456.00 |
| Average Selling Price | 181.38 |
| Unique Customers | 1,000 |

Test with `sql/07_business_analysis.sql` and the SQL data quality results. Customer counts use the fact keys so they respond to category and date filters.
