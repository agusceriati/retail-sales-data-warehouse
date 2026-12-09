# Data Quality and Reconciliation

## Verified during development

| Check | Observed result |
|---|---:|
| Original CSV and staging rows | 1,000 |
| Fact rows / analytical view rows | 1,000 / 1,000 |
| Distinct transaction IDs (view) | 1,000 |
| Customer / product dimensions | 1,000 / 3 |
| Units sold | 2,514 |
| Total sales | 456,000.00 |
| Average order value | 456.00 |
| Original observed transaction date range | 2023-01-01 to 2024-01-01 |
| Calendar before expansion | 345 dates, 21 missing in observed range |
| Calendar after expansion | 731 unique dates, zero missing, 2023-01-01 to 2024-12-31 |
| Amount/null-field exception query | No rows visible in supplied output |
| Sales after calendar expansion | 456,000.00; 1,000 rows; 2,514 units |

See [validation screenshots](../screenshots/README.md). The original CSV was also checked independently for unique transaction and customer IDs, nonempty fields, and exact quantity × price amounts.

## Revised build: required verification

`02_dim_customer.sql` rejects empty staging, missing or invalid attributes, duplicate transaction IDs and conflicting customer demographics. The revised DDL adds mandatory values, unique business keys, foreign keys and fact checks. `08_data_validation.sql` checks row counts, unique transactions, amounts, orphan keys, dimension duplicates, transaction-level source reconciliation and full-year calendar coverage. It raises an exception on a failing assertion.

The revised scripts have not been executed against a fresh PostgreSQL instance in this environment. Run the clean-build procedure in the README and retain the PASS output. The existing development screenshots do not prove the revised build passed.

## Reporting boundaries

The source contains transactions from 2023-01-01 through 2024-01-01. The full calendar is for filtering/time calculations, not evidence of sales coverage through December 2024. January 2024 is partial (two transactions). Do not label a partial month as a complete month or compare full 2023 against full 2024. No costs, margins, geographic data, SKU details or customer repeat history are provided.
