# Architecture

```mermaid
flowchart TD
    A[Retail sales CSV] --> B[PostgreSQL staging]
    B --> C[Customer dimension]
    B --> D[Product dimension]
    B --> E[Date dimension]
    B --> F[Sales fact]
    C --> F
    D --> F
    E --> F
    F --> G[Data quality checks]
    G --> H[SQL analytical view and queries]
    G --> I[Power BI star schema - planned]
    I --> J[DAX measures and reports - planned]
```

- **Extract/load:** positional CSV import into typed staging, with the header skipped.
- **Transform:** source checks, unique business keys, surrogate key generation, full-year calendar and dimensional lookup joins.
- **Serve:** SQL view for ad hoc analytics and KPI reconciliation; the four dimensional tables for the planned Power BI Import model.
- **Quality gate:** row counts, unique transaction IDs, valid amounts, orphan checks, row-level reconciliation and continuous calendar.

This is a small, full-load snapshot pipeline. It does not implement CDC, incremental ETL, customer history or orchestration. Build scripts require a new empty database; they are intentionally not destructive and are not a migration of the existing warehouse.
