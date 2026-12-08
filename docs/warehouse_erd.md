
# Retail Data Warehouse Design

## 1. Overview

The retail data warehouse was designed to support sales analysis, customer analysis, product performance reporting, and payment monitoring.

The warehouse uses a dimensional modelling approach based on a star schema. It contains five dimension tables and two fact tables.

## 2. Warehouse Architecture

The data flows through the following stages:

1. Source: Supabase PostgreSQL database (`shop` schema).
2. Staging: Raw copies of the seven source tables.
3. Transformation: Python ETL process.
4. Warehouse: Dimension and fact tables in the local PostgreSQL database (`retail_dw`).
5. Reporting: SQL analysis and Power BI dashboard.

## 3. Warehouse Tables

### Dimension tables

| Table | Purpose | Rows loaded |
|---|---|---:|
| dim_customer | Customer information | 310 |
| dim_product | Product information and category | 48 |
| dim_date | Calendar and date attributes | 293 |
| dim_address | Customer address information | 465 |
| dim_order | Order details and status | 1,500 |

### Fact tables

| Table | Grain | Rows loaded |
|---|---|---:|
| fact_sales | One row per order item | 3,651 |
| fact_payments | One row per payment record | 1,583 |

## 4. Entity Relationship Diagram

```mermaid
erDiagram
    dim_customer ||--o{ fact_sales : customer_key
    dim_product ||--o{ fact_sales : product_key
    dim_date ||--o{ fact_sales : date_key
    dim_address ||--o{ fact_sales : address_key
    dim_order ||--o{ fact_sales : order_key

    dim_order ||--o{ fact_payments : order_key
    dim_date ||--o{ fact_payments : date_key

    dim_customer {
        int customer_key PK
        int customer_id
    }

    dim_product {
        int product_key PK
        int product_id
        string product_name
        string category_name
    }

    dim_date {
        int date_key PK
        date full_date
    }

    dim_address {
        int address_key PK
        int address_id
    }

    dim_order {
        int order_key PK
        int order_id
    }

    fact_sales {
        int customer_key FK
        int product_key FK
        int date_key FK
        int address_key FK
        int order_key FK
        decimal sales_amount
        int quantity
    }

    fact_payments {
        int order_key FK
        int date_key FK
        decimal payment_amount
        string payment_status
        string payment_method
    }
```

## 5. Design Decisions

- A star-schema approach was selected to simplify analytical queries and reporting.
- Surrogate keys are used in the dimension tables to support warehouse relationships.
- `fact_sales` stores sales transactions at order-item level, allowing product-level and order-level analysis.
- `fact_payments` is kept separate from `fact_sales` because an order can have multiple payment records.
- Product category information is stored in `dim_product` as `category_name`; a separate category dimension was not created.
- The date dimension supports monthly, yearly, and other time-based analysis.
- Source data is preserved in the staging layer before warehouse transformation.

## 6. Initial Warehouse Load Results

| Table | Rows |
|---|---:|
| dim_customer | 310 |
| dim_product | 48 |
| dim_date | 293 |
| dim_address | 465 |
| dim_order | 1,500 |
| fact_sales | 3,651 |
| fact_payments | 1,583 |

All seven warehouse tables were successfully populated and validated after the ETL process.

## 7. Analytical Use

The warehouse supports:

- Monthly revenue analysis.
- Top-selling products by category.
- Customer lifetime value and segmentation.
- Payment success rate by payment method.
- New versus returning customer analysis.
- Power BI sales performance reporting.
