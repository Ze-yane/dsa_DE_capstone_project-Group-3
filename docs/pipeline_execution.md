
# Pipeline Execution Report

## ETL Execution Summary

The Python ETL pipeline successfully extracted data from the Supabase PostgreSQL source database and loaded it into the local PostgreSQL data warehouse.

## Source Tables Loaded

| Source Table | Rows Loaded |
|---|---:|
| customers | 310 |
| products | 48 |
| addresses | 465 |
| orders | 1,500 |
| order_items | 3,651 |
| payments | 1,583 |
| categories | 8 |

## Warehouse Tables Loaded

| Warehouse Table | Rows Loaded |
|---|---:|
| dim_customer | 310 |
| dim_product | 48 |
| dim_date | 293 |
| dim_address | 465 |
| dim_order | 1,500 |
| fact_sales | 3,651 |
| fact_payments | 1,583 |

## Execution Result

**Status:** Successful

The pipeline completed extraction, staging, transformation, loading, and row-count validation.

## Limitation

The current implementation performs a full refresh. Incremental extraction, automated retry, and persistent execution logging remain future improvements.
