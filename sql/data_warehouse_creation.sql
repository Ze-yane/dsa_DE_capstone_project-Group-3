-- CUSTOMER DIMENSION
-- Stores customer details for retail analysis.

CREATE TABLE dim_customer (
    customer_key SERIAL PRIMARY KEY,
    customer_id INTEGER UNIQUE,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(50),
    signup_date DATE,
    is_active BOOLEAN
);

-- PRODUCT DIMENSION
-- Stores product details and their category information.

CREATE TABLE dim_product (
    product_key SERIAL PRIMARY KEY,
    product_id INTEGER UNIQUE,
    product_name VARCHAR(255),
    sku VARCHAR(100),
    category_id INTEGER,
    category_name VARCHAR(150),
    unit_price NUMERIC(12,2),
    cost_price NUMERIC(12,2),
    is_active BOOLEAN
);


-- DATE DIMENSION
CREATE TABLE dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE,
    day INTEGER,
    month INTEGER,
    month_name VARCHAR(20),
    quarter INTEGER,
    year INTEGER
);

-- ADDRESS DIMENSION
CREATE TABLE dim_address (
    address_key SERIAL PRIMARY KEY,
    address_id INTEGER UNIQUE,
    customer_id INTEGER,
    address_type VARCHAR(50),
    address_line TEXT,
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(30),
    is_default BOOLEAN
);

-- ORDER DIMENSION
CREATE TABLE dim_order (
    order_key SERIAL PRIMARY KEY,
    order_id INTEGER UNIQUE,
    order_status VARCHAR(50),
    order_date DATE
);

-- SALES FACT TABLE
CREATE TABLE fact_sales (
    sales_key SERIAL PRIMARY KEY,
    order_id INTEGER,
    order_item_id INTEGER,
    customer_key INTEGER REFERENCES dim_customer(customer_key),
    product_key INTEGER REFERENCES dim_product(product_key),
    date_key INTEGER REFERENCES dim_date(date_key),
    address_key INTEGER REFERENCES dim_address(address_key),
    order_key INTEGER REFERENCES dim_order(order_key),
    quantity INTEGER,
    unit_price NUMERIC(12,2),
    discount_pct NUMERIC(5,2),
    sales_amount NUMERIC(14,2)
);

-- PAYMENTS FACT TABLE
CREATE TABLE fact_payments (
    payment_key SERIAL PRIMARY KEY,
    payment_id INTEGER UNIQUE,
    order_key INTEGER REFERENCES dim_order(order_key),
    date_key INTEGER REFERENCES dim_date(date_key),
    payment_method VARCHAR(50),
    payment_status VARCHAR(50),
    amount NUMERIC(14,2),
    transaction_ref VARCHAR(255),
    paid_at TIMESTAMPTZ
);

-- CHECKING THE TABLES CREATED IN THE WAREHOUSE

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;


