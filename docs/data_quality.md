
# Data Quality Report

## Overview
Data profiling was performed on all seven source tables before loading them into the warehouse.

## Key Findings

- Customers: 15 missing email values and 12 missing phone values.
- Products: 5 missing cost_price values.
- Orders: 15 zero-value orders and 1 negative-value order.
- Order items: 5 records contain negative quantities.
- Payments: 85 missing transaction references, all associated with pending payments.
- Payment records: 217 failed, 85 pending, 59 refunded, and 1,222 successful.
- Orders: 7 records have a ₦1,500 difference between recorded totals and calculated item totals.
- Dates: 6 orders have dates beyond the current reporting period.

## Data Quality Approach

- Missing values were identified and documented.
- Duplicate and inconsistent records were investigated.
- Invalid references were checked.
- Suspicious financial values were flagged for review.
- Source records were preserved rather than deleting potentially meaningful transactions.

## Conclusion

The profiling process identified data quality issues that should be considered when interpreting sales and payment reports.
