
import os
import psycopg2
from psycopg2 import sql
from decimal import Decimal
from dotenv import load_dotenv


# 1. LOAD DATABASE CREDENTIALS

load_dotenv()

source_conn = None
target_conn = None

try:

    # 2. CONNECT TO BOTH DATABASES

    source_conn = psycopg2.connect(
        host=os.getenv("SOURCE_HOST"),
        port=os.getenv("SOURCE_PORT"),
        database=os.getenv("SOURCE_DATABASE"),
        user=os.getenv("SOURCE_USER"),
        password=os.getenv("SOURCE_PASSWORD"),
        sslmode="require"
    )

    target_conn = psycopg2.connect(
        host=os.getenv("TARGET_HOST"),
        port=os.getenv("TARGET_PORT"),
        database=os.getenv("TARGET_DATABASE"),
        user=os.getenv("TARGET_USER"),
        password=os.getenv("TARGET_PASSWORD")
    )

    src = source_conn.cursor()
    dst = target_conn.cursor()

    print("Both databases connected successfully.")

    # 3. LOAD SEVEN ORIGINAL TABLES INTO STAGING

    staging_tables = [
        "customers",
        "products",
        "addresses",
        "orders",
        "order_items",
        "payments",
        "categories"
    ]

    print("\nLOADING STAGING TABLES")
    print("----------------------")

    for table in staging_tables:

        # Get original column names and data types
        src.execute("""
            SELECT a.attname,
                   pg_catalog.format_type(a.atttypid, a.atttypmod)
            FROM pg_attribute a
            JOIN pg_class c ON a.attrelid = c.oid
            JOIN pg_namespace n ON c.relnamespace = n.oid
            WHERE n.nspname = 'shop'
              AND c.relname = %s
              AND a.attnum > 0
              AND NOT a.attisdropped
            ORDER BY a.attnum
        """, (table,))

        columns = src.fetchall()

        if not columns:
            raise Exception(f"Source table not found: {table}")

        # Recreate staging table using source structure
        dst.execute(
            sql.SQL("DROP TABLE IF EXISTS {} CASCADE")
            .format(sql.Identifier("staging", table))
        )

        column_definitions = sql.SQL(", ").join(
            sql.SQL("{} {}").format(
                sql.Identifier(column),
                sql.SQL(data_type)
            )
            for column, data_type in columns
        )

        dst.execute(
            sql.SQL("CREATE TABLE {} ({})").format(
                sql.Identifier("staging", table),
                column_definitions
            )
        )

        # Extract source records
        src.execute(
            sql.SQL("SELECT * FROM shop.{}").format(
                sql.Identifier(table)
            )
        )

        rows = src.fetchall()

        # Insert records into staging
        if rows:

            placeholders = sql.SQL(", ").join(
                sql.Placeholder() for _ in columns
            )

            column_names = sql.SQL(", ").join(
                sql.Identifier(column)
                for column, _ in columns
            )

            insert_query = sql.SQL(
                "INSERT INTO {} ({}) VALUES ({})"
            ).format(
                sql.Identifier("staging", table),
                column_names,
                placeholders
            )

            dst.executemany(insert_query, rows)

        print(f"{table}: {len(rows)} rows loaded")

    # 4. EXTRACT CUSTOMERS

    src.execute("""
        SELECT customer_id, first_name, last_name,
               email, phone, signup_date, is_active
        FROM shop.customers
    """)

    customers_data = src.fetchall()
    print("\nCustomers extracted:", len(customers_data))

    # 5. EXTRACT PRODUCTS WITH CATEGORY NAMES

    src.execute("""
        SELECT p.product_id, p.product_name, p.sku,
               p.category_id, c.category_name,
               p.unit_price, p.cost_price, p.is_active
        FROM shop.products p
        LEFT JOIN shop.categories c
        ON p.category_id = c.category_id
    """)

    products_data = src.fetchall()
    print("Products extracted:", len(products_data))

    # 6. EXTRACT ADDRESSES

    src.execute("""
        SELECT address_id, customer_id, address_type,
               address_line, city, state, country,
               postal_code, is_default
        FROM shop.addresses
    """)

    addresses_data = src.fetchall()
    print("Addresses extracted:", len(addresses_data))

    # 7. EXTRACT ORDERS

    src.execute("""
        SELECT order_id, status, order_date::date
        FROM shop.orders
    """)

    orders_data = src.fetchall()
    print("Orders extracted:", len(orders_data))

    # 8. EXTRACT DISTINCT ORDER AND PAYMENT DATES

    src.execute("""
        SELECT order_date::date
        FROM shop.orders

        UNION

        SELECT paid_at::date
        FROM shop.payments
        WHERE paid_at IS NOT NULL
    """)

    dates = sorted(row[0] for row in src.fetchall())

    dates_data = [
        (
            int(d.strftime("%Y%m%d")),
            d,
            d.day,
            d.month,
            d.strftime("%B"),
            (d.month - 1) // 3 + 1,
            d.year
        )
        for d in dates
    ]

    print("Distinct dates extracted:", len(dates_data))

    # 9. EXTRACT SALES RECORDS

    src.execute("""
        SELECT o.order_id,
               oi.order_item_id,
               o.customer_id,
               oi.product_id,
               o.order_date::date,
               o.shipping_address_id,
               oi.quantity,
               oi.unit_price,
               oi.discount_pct
        FROM shop.order_items oi
        JOIN shop.orders o
        ON oi.order_id = o.order_id
    """)

    sales_source = src.fetchall()
    print("Sales records extracted:", len(sales_source))

    # 10. EXTRACT PAYMENT RECORDS

    src.execute("""
        SELECT payment_id, order_id, paid_at::date,
               payment_method, payment_status,
               amount, transaction_ref, paid_at
        FROM shop.payments
    """)

    payments_source = src.fetchall()
    print("Payment records extracted:", len(payments_source))

    # 11. CLEAR PREVIOUS WAREHOUSE DATA

    print("\nPreparing warehouse for loading...")

    dst.execute("""
        TRUNCATE TABLE
            fact_sales,
            fact_payments,
            dim_customer,
            dim_product,
            dim_date,
            dim_address,
            dim_order
        RESTART IDENTITY
    """)

    # 12. LOAD DIMENSION TABLES

    dst.executemany("""
        INSERT INTO dim_customer (
            customer_id, first_name, last_name,
            email, phone, signup_date, is_active
        )
        VALUES (%s,%s,%s,%s,%s,%s,%s)
    """, customers_data)

    dst.executemany("""
        INSERT INTO dim_product (
            product_id, product_name, sku,
            category_id, category_name,
            unit_price, cost_price, is_active
        )
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
    """, products_data)

    dst.executemany("""
        INSERT INTO dim_address (
            address_id, customer_id, address_type,
            address_line, city, state, country,
            postal_code, is_default
        )
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, addresses_data)

    dst.executemany("""
        INSERT INTO dim_order (
            order_id, order_status, order_date
        )
        VALUES (%s,%s,%s)
    """, orders_data)

    dst.executemany("""
        INSERT INTO dim_date (
            date_key, full_date, day, month,
            month_name, quarter, year
        )
        VALUES (%s,%s,%s,%s,%s,%s,%s)
    """, dates_data)

    print("\nAll five dimension tables loaded.")

    # 13. GET GENERATED DIMENSION KEYS

    dst.execute("""
        SELECT customer_id, customer_key
        FROM dim_customer
    """)
    customers = dict(dst.fetchall())

    dst.execute("""
        SELECT product_id, product_key
        FROM dim_product
    """)
    products = dict(dst.fetchall())

    dst.execute("""
        SELECT address_id, address_key
        FROM dim_address
    """)
    addresses = dict(dst.fetchall())

    dst.execute("""
        SELECT order_id, order_key
        FROM dim_order
    """)
    orders = dict(dst.fetchall())

    dst.execute("""
        SELECT full_date, date_key
        FROM dim_date
    """)
    dates = dict(dst.fetchall())

    # 14. TRANSFORM SALES DATA

    sales = []

    for row in sales_source:

        (
            order_id, item_id, customer_id, product_id,
            order_date, address_id, quantity,
            price, discount
        ) = row

        if discount is None:
            discount = Decimal("0")

        sales_amount = (
            Decimal(str(quantity))
            * Decimal(str(price))
            * (
                Decimal("1")
                - Decimal(str(discount)) / Decimal("100")
            )
        )

        sales.append((
            order_id,
            item_id,
            customers[customer_id],
            products[product_id],
            dates[order_date],
            addresses.get(address_id),
            orders[order_id],
            quantity,
            price,
            discount,
            sales_amount
        ))

    print("Sales transformation completed.")

    # 15. TRANSFORM PAYMENT DATA

    payments = []

    for row in payments_source:

        (
            payment_id, order_id, paid_date,
            method, status, amount, reference, paid_at
        ) = row

        payments.append((
            payment_id,
            orders[order_id],
            dates.get(paid_date) if paid_date else None,
            method,
            status,
            amount,
            reference,
            paid_at
        ))

    print("Payment transformation completed.")

    # 16. LOAD SALES FACT TABLE

    dst.executemany("""
        INSERT INTO fact_sales (
            order_id, order_item_id, customer_key,
            product_key, date_key, address_key,
            order_key, quantity, unit_price,
            discount_pct, sales_amount
        )
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, sales)

    print("Sales fact table loaded:", len(sales))

    # 17. LOAD PAYMENT FACT TABLE

    dst.executemany("""
        INSERT INTO fact_payments (
            payment_id, order_key, date_key,
            payment_method, payment_status,
            amount, transaction_ref, paid_at
        )
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s)
    """, payments)

    print("Payment fact table loaded:", len(payments))

    # 18. COMMIT TRANSACTION

    target_conn.commit()

    print("\nSTAGING AND WAREHOUSE ETL COMPLETED SUCCESSFULLY!")

    # 19. VALIDATE STAGING TABLES

    print("\nSTAGING VALIDATION")
    print("------------------")

    for table in staging_tables:

        dst.execute(
            sql.SQL("SELECT COUNT(*) FROM {}")
            .format(sql.Identifier("staging", table))
        )

        print(f"{table}: {dst.fetchone()[0]}")

    # 20. VALIDATE WAREHOUSE TABLES

    warehouse_tables = [
        "dim_customer",
        "dim_product",
        "dim_date",
        "dim_address",
        "dim_order",
        "fact_sales",
        "fact_payments"
    ]

    print("\nWAREHOUSE VALIDATION")
    print("--------------------")

    for table in warehouse_tables:

        dst.execute(
            sql.SQL("SELECT COUNT(*) FROM {}")
            .format(sql.Identifier("public", table))
        )

        print(f"{table}: {dst.fetchone()[0]}")

except Exception as error:

    if target_conn:
        target_conn.rollback()

    print("\nETL PROCESS FAILED!")
    print("Error:", error)

    raise

finally:

    if source_conn:
        source_conn.close()

    if target_conn:
        target_conn.close()

    print("\nDatabase connections closed.")
