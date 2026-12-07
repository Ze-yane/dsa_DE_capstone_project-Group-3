
-- DATA WAREHOUSE DESIGN

-- =====================================================
-- PROJECT: ONLINE RETAIL DATA PLATFORM
-- FILE: 02_data_warehouse_design.sql
-- PURPOSE: Document the data warehouse design
-- =====================================================

-- 1. WAREHOUSE OVERVIEW
-- The warehouse was designed to support retail sales
-- reporting and business analysis.
--
-- It uses a star-schema-style structure consisting of
-- five dimension tables and two fact tables.

-- 2. DIMENSION TABLES
--
-- dim_customer: Stores customer information.
-- dim_product: Stores product and category information.
-- dim_date: Stores dates for sales and payment analysis.
-- dim_address: Stores customer address information.
-- dim_order: Stores order status and order date.

-- 3. FACT TABLES
--
-- fact_sales: Stores individual sales transactions
-- and calculated sales amounts.
--
-- fact_payments: Stores payment transactions,
-- including payment method, status and amount.

-- 4. TABLE RELATIONSHIPS
--
-- dim_customer.customer_key -> fact_sales.customer_key
-- dim_product.product_key -> fact_sales.product_key
-- dim_date.date_key -> fact_sales.date_key
-- dim_address.address_key -> fact_sales.address_key
-- dim_order.order_key -> fact_sales.order_key
--
-- dim_order.order_key -> fact_payments.order_key
-- dim_date.date_key -> fact_payments.date_key

-- 5. DESIGN DECISIONS
--
-- Surrogate keys are used for dimension tables.
-- Product category information is included in dim_product.
-- Sales and payments are stored in separate fact tables
-- because they represent different business activities.
--
-- Foreign keys connect fact tables to dimensions.
-- The design supports product, customer, date,
-- order and payment analysis.

-- END OF DATA WAREHOUSE DESIGN

