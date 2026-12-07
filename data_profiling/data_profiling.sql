SELECT COUNT(*)
FROM shop.customers;

SELECT 'customers' AS table_name, COUNT(*) AS total_records
FROM shop.customers

UNION ALL

SELECT 'addresses', COUNT(*)
FROM shop.addresses

UNION ALL

SELECT 'categories', COUNT(*)
FROM shop.categories

UNION ALL

SELECT 'products', COUNT(*)
FROM shop.products

UNION ALL

SELECT 'orders', COUNT(*)
FROM shop.orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM shop.order_items

UNION ALL

SELECT 'payments', COUNT(*)
FROM shop.payments;



-- Checking the customers table to see if any important customer information is missing

SELECT
    COUNT(*) AS total_customers,

    -- Checking whether any customer records are missing their unique ID
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,

    -- Checking for customers whose first or last names were not provided
    COUNT(*) FILTER (WHERE first_name IS NULL) AS missing_first_name,
    COUNT(*) FILTER (WHERE last_name IS NULL) AS missing_last_name,

    -- Checking whether customers have missing contact information
    COUNT(*) FILTER (WHERE email IS NULL) AS missing_email,
    COUNT(*) FILTER (WHERE phone IS NULL) AS missing_phone,

    -- Checking whether the customer's registration date is missing
    COUNT(*) FILTER (WHERE signup_date IS NULL) AS missing_signup_date

FROM shop.customers;


-- Checking whether any email addresses are associated
-- with more than one customer record.
-- Missing emails are excluded because they cannot be used
-- to identify duplicate customer contact details.

SELECT
    email,
    COUNT(*) AS number_of_customers

FROM shop.customers

WHERE email IS NOT NULL

GROUP BY email

HAVING COUNT(*) > 1

ORDER BY number_of_customers DESC;


-- Checking for duplicate customer emails without considering
-- uppercase and lowercase differences.
-- This helps us identify emails that may look different
-- but represent the same email address.

SELECT
    LOWER(TRIM(email)) AS normalized_email,
    COUNT(*) AS number_of_customers

FROM shop.customers

WHERE email IS NOT NULL

GROUP BY LOWER(TRIM(email))

HAVING COUNT(*) > 1

ORDER BY number_of_customers DESC;


-- Looking at the customer records that share the same email.
-- We need to inspect the IDs and names before deciding
-- whether these are genuine duplicate records or shared emails.

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    signup_date
FROM shop.customers
WHERE LOWER(TRIM(email)) IN (
    SELECT
        LOWER(TRIM(email))
    FROM shop.customers
    WHERE email IS NOT NULL
    GROUP BY LOWER(TRIM(email))
    HAVING COUNT(*) > 1
)
ORDER BY LOWER(TRIM(email)), customer_id;


-- Checking whether customers with repeated email addresses
-- have placed orders.
-- This helps us understand whether both customer records
-- are actively used in the retail system.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    COUNT(o.order_id) AS total_orders
FROM shop.customers AS c
LEFT JOIN shop.orders AS o
    ON c.customer_id = o.customer_id
WHERE LOWER(TRIM(c.email)) IN (
    SELECT
        LOWER(TRIM(email))
    FROM shop.customers
    WHERE email IS NOT NULL
    GROUP BY LOWER(TRIM(email))
    HAVING COUNT(*) > 1
)
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
ORDER BY
    LOWER(TRIM(c.email)),
    c.customer_id;


-- Checking the address records belonging to customers
-- with repeated email addresses.
-- This helps us compare their registered address information
-- before deciding how to handle potential duplicates.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    COUNT(a.customer_id) AS total_addresses
FROM shop.customers AS c
LEFT JOIN shop.addresses AS a
    ON c.customer_id = a.customer_id
WHERE LOWER(TRIM(c.email)) IN (
    SELECT
        LOWER(TRIM(email))
    FROM shop.customers
    WHERE email IS NOT NULL
    GROUP BY LOWER(TRIM(email))
    HAVING COUNT(*) > 1
)
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email
ORDER BY
    LOWER(TRIM(c.email)),
    c.customer_id;


-- Reviewing the actual addresses linked to customers
-- with repeated email addresses.
-- We want to see whether the paired customer records
-- have identical or different address information.

SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    a.address_type,
    a.address_line,
    a.city,
    a.state,
    a.country,
    a.postal_code,
    a.is_default
FROM shop.customers AS c
JOIN shop.addresses AS a
    ON c.customer_id = a.customer_id
WHERE LOWER(TRIM(c.email)) IN (
    SELECT
        LOWER(TRIM(email))
    FROM shop.customers
    WHERE email IS NOT NULL
    GROUP BY LOWER(TRIM(email))
    HAVING COUNT(*) > 1
)
ORDER BY
    LOWER(TRIM(c.email)),
    c.customer_id,
    a.is_default DESC;


-- Checking how many customer records have missing phone numbers.
-- We also want to see the affected customer IDs so that
-- we can understand the extent of the missing information.

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    phone
FROM shop.customers
WHERE phone IS NULL
ORDER BY customer_id;


-- Finding customers whose email addresses are missing.
-- This allows us to identify the affected records
-- and check whether other customer information is available.

SELECT
    customer_id,
    first_name,
    last_name,
    phone,
    signup_date,
    is_active
FROM shop.customers
WHERE email IS NULL
ORDER BY customer_id;


-- Checking whether the same phone number appears
-- in more than one customer record.
-- Missing phone numbers are excluded from this check.

SELECT
    phone,
    COUNT(*) AS number_of_customers
FROM shop.customers
WHERE phone IS NOT NULL
GROUP BY phone
HAVING COUNT(*) > 1
ORDER BY number_of_customers DESC;


-- Identifying customers who share the same phone number.
-- We want to inspect their names, email addresses and IDs
-- before deciding whether these are genuine duplicates.

SELECT
    customer_id,
    first_name,
    last_name,
    email,
    phone,
    signup_date
FROM shop.customers
WHERE phone IN (
    SELECT
        phone
    FROM shop.customers
    WHERE phone IS NOT NULL
    GROUP BY phone
    HAVING COUNT(*) > 1
)
ORDER BY phone, customer_id;

-- Checking whether any customer ID appears more than once.
-- Customer IDs should be unique because they identify
-- individual customer records.

SELECT
    customer_id,
    COUNT(*) AS number_of_records
FROM shop.customers
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY number_of_records DESC;


-- Checking whether any customer ID appears more than once.
-- Each customer ID should identify exactly one customer record.

SELECT
    customer_id,
    COUNT(*) AS number_of_records
FROM shop.customers
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY number_of_records DESC;


-- Getting a quick overview of the orders table.
-- We want to confirm the total number of orders
-- before checking for data-quality issues.

SELECT
    COUNT(*) AS total_orders
FROM shop.orders;


-- Checking the orders table for missing values.
-- These fields are important for identifying orders,
-- linking them to customers and understanding order values.

SELECT
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE shipping_address_id IS NULL) AS missing_shipping_address_id,
    COUNT(*) FILTER (WHERE order_date IS NULL) AS missing_order_date,
    COUNT(*) FILTER (WHERE status IS NULL) AS missing_status,
    COUNT(*) FILTER (WHERE total_amount IS NULL) AS missing_total_amount
FROM shop.orders;


-- Checking whether any order ID appears more than once.
-- Each order should have its own unique identifier.

SELECT
    order_id,
    COUNT(*) AS number_of_records
FROM shop.orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY number_of_records DESC;

-- Checking whether every order is linked to an existing customer.
-- A missing match would mean the order references
-- a customer ID that cannot be found in the customers table.

SELECT
    o.order_id,
    o.customer_id
FROM shop.orders AS o
LEFT JOIN shop.customers AS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL
ORDER BY o.order_id;


-- Checking whether every order references an existing shipping address.
-- This helps us identify orders linked to address records
-- that do not exist in the addresses table.

SELECT
    o.order_id,
    o.customer_id,
    o.shipping_address_id
FROM shop.orders AS o
LEFT JOIN shop.addresses AS a
    ON o.shipping_address_id = a.address_id
WHERE a.address_id IS NULL
ORDER BY o.order_id;


-- Listing the different order statuses and counting
-- how many orders fall under each status.
-- This helps us understand the order lifecycle
-- and identify unexpected status values.

SELECT
    status,
    COUNT(*) AS number_of_orders
FROM shop.orders
GROUP BY status
ORDER BY number_of_orders DESC;


-- Standardizing the appearance of order statuses for profiling.
-- LOWER removes capitalization differences, while TRIM
-- removes accidental spaces around status values.
-- We are only checking the result here, not changing source data.

SELECT
    LOWER(TRIM(status)) AS normalized_status,
    COUNT(*) AS number_of_orders
FROM shop.orders
GROUP BY LOWER(TRIM(status))
ORDER BY number_of_orders DESC;

-- Checking the overall distribution of order amounts.
-- We want to identify the smallest, largest and average
-- order values, as well as any zero or negative amounts.

SELECT
    COUNT(*) AS total_orders,
    MIN(total_amount) AS minimum_order_amount,
    MAX(total_amount) AS maximum_order_amount,
    ROUND(AVG(total_amount), 2) AS average_order_amount,
    COUNT(*) FILTER (WHERE total_amount = 0) AS zero_amount_orders,
    COUNT(*) FILTER (WHERE total_amount < 0) AS negative_amount_orders
FROM shop.orders;


-- Identifying orders with zero or negative total amounts.
-- We want to inspect their order dates, statuses and customer IDs
-- before deciding whether these values are valid or need correction.

SELECT
    order_id,
    customer_id,
    shipping_address_id,
    order_date,
    status,
    total_amount
FROM shop.orders
WHERE total_amount <= 0
ORDER BY total_amount, order_date;


-- Checking payment records for orders with zero or negative totals.
-- This will help us understand whether the unusual order amounts
-- are connected to refunds, failed payments or missing payments.

SELECT
    o.order_id,
    o.total_amount AS order_total,
    o.status AS order_status,
    p.payment_id,
    p.payment_method,
    p.payment_status,
    p.amount AS payment_amount,
    p.paid_at
FROM shop.orders AS o
LEFT JOIN shop.payments AS p
    ON o.order_id = p.order_id
WHERE o.total_amount <= 0
ORDER BY o.order_id, p.payment_id;

-- Checking the products and quantities inside orders with
-- zero or negative totals.
-- This helps us see whether the order totals agree with
-- the items recorded for each order.

SELECT
    o.order_id,
    o.total_amount AS order_total,
    oi.order_item_id,
    oi.product_id,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    (oi.quantity * oi.unit_price) AS item_subtotal
FROM shop.orders AS o
LEFT JOIN shop.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.total_amount <= 0
ORDER BY o.order_id, oi.order_item_id;

-- Checking all order items for zero or negative quantities.
-- We want to know whether order 300 is an isolated issue
-- or part of a wider pattern in the source data.

SELECT
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct,
    (quantity * unit_price) AS item_subtotal
FROM shop.order_items
WHERE quantity <= 0
ORDER BY quantity, order_id;

-- Reviewing the five orders that contain negative quantities.
-- We are checking their order totals, statuses and payment records
-- to see whether the negative quantities have a consistent explanation.

SELECT
    o.order_id,
    o.status AS order_status,
    o.total_amount AS order_total,
    p.payment_id,
    p.payment_status,
    p.amount AS payment_amount,
    p.payment_method
FROM shop.orders AS o
LEFT JOIN shop.payments AS p
    ON o.order_id = p.order_id
WHERE o.order_id IN (300, 600, 900, 1200, 1500)
ORDER BY o.order_id;


-- Looking at every product in the five affected orders.
-- This helps us understand how the negative-quantity items
-- relate to the other products and the final order totals.

SELECT
    oi.order_id,
    oi.product_id,
    pr.product_name,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    ROUND(
        oi.quantity * oi.unit_price *
        (1 - COALESCE(oi.discount_pct, 0) / 100),
        2
    ) AS calculated_item_total
FROM shop.order_items AS oi
LEFT JOIN shop.products AS pr
    ON oi.product_id = pr.product_id
WHERE oi.order_id IN (300, 600, 900, 1200, 1500)
ORDER BY oi.order_id, oi.order_item_id;

-- Comparing the calculated value of order items with the
-- total amount stored in the orders table.
-- This helps us identify differences that may need investigation.

SELECT
    o.order_id,
    o.status AS order_status,
    o.total_amount AS recorded_order_total,

    COALESCE(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - COALESCE(oi.discount_pct, 0) / 100)
        ), 0
    ) AS calculated_items_total,

    o.total_amount - COALESCE(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - COALESCE(oi.discount_pct, 0) / 100)
        ), 0
    ) AS difference

FROM shop.orders AS o
LEFT JOIN shop.order_items AS oi
    ON o.order_id = oi.order_id

WHERE o.order_id IN (300, 600, 900, 1200, 1500)

GROUP BY
    o.order_id,
    o.status,
    o.total_amount

ORDER BY o.order_id;

-- Checking whether other orders have a difference between
-- their recorded totals and the calculated value of their items.
-- We are looking for repeated charges or unexplained discrepancies.

SELECT
    o.order_id,
    o.total_amount AS recorded_order_total,

    ROUND(
        COALESCE(
            SUM(
                oi.quantity * oi.unit_price *
                (1 - COALESCE(oi.discount_pct, 0) / 100)
            ), 0
        ), 2
    ) AS calculated_items_total,

    ROUND(
        o.total_amount - COALESCE(
            SUM(
                oi.quantity * oi.unit_price *
                (1 - COALESCE(oi.discount_pct, 0) / 100)
            ), 0
        ), 2
    ) AS difference

FROM shop.orders AS o
LEFT JOIN shop.order_items AS oi
    ON o.order_id = oi.order_id

GROUP BY
    o.order_id,
    o.total_amount

HAVING ABS(
    o.total_amount - COALESCE(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - COALESCE(oi.discount_pct, 0) / 100)
        ), 0
    )
) > 0

ORDER BY difference DESC
LIMIT 20;

-- Checking the shipping addresses of orders with an extra ₦1,500.
-- We want to see whether the additional amount could be connected
-- to a particular delivery location or shipping arrangement.

SELECT
    o.order_id,
    o.total_amount AS order_total,
    a.address_type,
    a.city,
    a.state,
    a.country,
    a.is_default
FROM shop.orders AS o
JOIN shop.addresses AS a
    ON o.shipping_address_id = a.address_id
WHERE o.order_id IN (200, 400, 600, 800, 1000, 1200, 1400)
ORDER BY o.order_id;

-- Grouping orders by the difference between their recorded totals
-- and calculated item totals.
-- This helps us identify whether the ₦1,500 difference is a
-- consistent pattern across the entire dataset.

WITH order_totals AS (
    SELECT
        o.order_id,
        o.total_amount,
        COALESCE(
            SUM(
                oi.quantity * oi.unit_price *
                (1 - COALESCE(oi.discount_pct, 0) / 100)
            ), 0
        ) AS calculated_items_total
    FROM shop.orders AS o
    LEFT JOIN shop.order_items AS oi
        ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.total_amount
)

SELECT
    ROUND(total_amount - calculated_items_total, 2) AS difference,
    COUNT(*) AS number_of_orders
FROM order_totals
WHERE ROUND(total_amount - calculated_items_total, 2) <> 0
GROUP BY ROUND(total_amount - calculated_items_total, 2)
ORDER BY number_of_orders DESC;

-- Checking the date range covered by the orders table.
-- We also want to see how many orders were placed on each day
-- so we can understand the distribution of order activity.

SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(DISTINCT DATE(order_date)) AS active_order_days,
    COUNT(*) AS total_orders
FROM shop.orders;


-- Finding orders dated after 3 December 2026.
-- We want to identify future-dated records that may need
-- investigation before the data is used for reporting.

SELECT
    order_id,
    customer_id,
    order_date,
    status,
    total_amount
FROM shop.orders
WHERE order_date > TIMESTAMPTZ '2026-12-03 23:59:59+00'
ORDER BY order_date;


-- Checking the order_items table for missing values.
-- We want to know whether important details such as order IDs,
-- product IDs, quantities and prices are missing.

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (WHERE order_item_id IS NULL) AS missing_order_item_id,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE product_id IS NULL) AS missing_product_id,
    COUNT(*) FILTER (WHERE quantity IS NULL) AS missing_quantity,
    COUNT(*) FILTER (WHERE unit_price IS NULL) AS missing_unit_price,
    COUNT(*) FILTER (WHERE discount_pct IS NULL) AS missing_discount_pct

FROM shop.order_items;

-- Checking whether any order item ID appears more than once.
-- Each order item should have its own unique ID.

SELECT
    order_item_id,
    COUNT(*) AS number_of_occurrences

FROM shop.order_items

GROUP BY order_item_id

HAVING COUNT(*) > 1

ORDER BY number_of_occurrences DESC;

-- Checking whether every order item belongs to an existing order.
-- This helps us find order items that point to missing orders.

SELECT
    oi.order_item_id,
    oi.order_id

FROM shop.order_items AS oi

LEFT JOIN shop.orders AS o
    ON oi.order_id = o.order_id

WHERE o.order_id IS NULL

ORDER BY oi.order_item_id;

-- Checking whether every order item refers to an existing product.
-- An order item should not contain a product ID that is missing
-- from the products table.

SELECT
    oi.order_item_id,
    oi.product_id

FROM shop.order_items AS oi

LEFT JOIN shop.products AS p
    ON oi.product_id = p.product_id

WHERE p.product_id IS NULL

ORDER BY oi.order_item_id;

-- Checking the quantity values recorded for order items.
-- Zero or negative quantities need investigation because
-- they may represent errors, returns or reversed transactions.

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE quantity = 0
    ) AS zero_quantity_records,

    COUNT(*) FILTER (
        WHERE quantity < 0
    ) AS negative_quantity_records,

    COUNT(*) FILTER (
        WHERE quantity > 0
    ) AS positive_quantity_records,

    MIN(quantity) AS minimum_quantity,
    MAX(quantity) AS maximum_quantity

FROM shop.order_items;

-- Checking unit prices to identify unusual or invalid values.
-- A zero or negative price may need investigation before
-- we use these records for revenue calculations.

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE unit_price = 0
    ) AS zero_price_records,

    COUNT(*) FILTER (
        WHERE unit_price < 0
    ) AS negative_price_records,

    COUNT(*) FILTER (
        WHERE unit_price > 0
    ) AS positive_price_records,

    MIN(unit_price) AS minimum_unit_price,
    MAX(unit_price) AS maximum_unit_price

FROM shop.order_items;

-- Checking discount percentages for values outside the valid range.
-- Discounts should normally be between 0% and 100%.

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE discount_pct = 0
    ) AS no_discount_records,

    COUNT(*) FILTER (
        WHERE discount_pct < 0
    ) AS negative_discount_records,

    COUNT(*) FILTER (
        WHERE discount_pct > 100
    ) AS discount_above_100_records,

    MIN(discount_pct) AS minimum_discount,
    MAX(discount_pct) AS maximum_discount

FROM shop.order_items;

-- Checking for repeated order item details.
-- Even when item IDs are different, the same product details
-- might have been recorded more than once in an order.

SELECT
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct,
    COUNT(*) AS number_of_occurrences

FROM shop.order_items

GROUP BY
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct

HAVING COUNT(*) > 1

ORDER BY number_of_occurrences DESC;

-- Viewing the individual records behind the repeated item details.
-- We include the unique order_item_id to distinguish each row
-- and check whether the repeated entries look intentional.

SELECT
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct,
    created_at

FROM shop.order_items

WHERE order_id IN (643, 132, 783, 440, 1327, 199, 697, 647)

ORDER BY order_id, product_id, order_item_id;

-- Reviewing the five order items with negative quantities.
-- We want to understand which orders they belong to and
-- whether their other transaction details provide useful clues.

SELECT
    oi.order_item_id,
    oi.order_id,
    oi.product_id,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    oi.created_at

FROM shop.order_items AS oi

LEFT JOIN shop.products AS p
    ON oi.product_id = p.product_id

WHERE oi.quantity < 0

ORDER BY oi.order_id;


-- Comparing order item prices with the current product prices.
-- This helps us identify price differences that may need explanation.
-- Historical prices can legitimately differ from current prices.

SELECT
    oi.order_item_id,
    oi.order_id,
    p.product_name,
    oi.unit_price AS recorded_order_price,
    p.unit_price AS current_product_price,

    oi.unit_price - p.unit_price AS price_difference

FROM shop.order_items AS oi

JOIN shop.products AS p
    ON oi.product_id = p.product_id

WHERE oi.unit_price <> p.unit_price

ORDER BY ABS(oi.unit_price - p.unit_price) DESC

LIMIT 20;


-- Calculating the net value of each order item after discount.
-- This helps us confirm that discounts are applied within
-- a reasonable range and that the resulting amounts are valid.

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE (unit_price * quantity) < 0
    ) AS negative_gross_values,

    COUNT(*) FILTER (
        WHERE (
            unit_price * quantity * (1 - discount_pct / 100)
        ) < 0
    ) AS negative_net_values,

    MIN(
        unit_price * quantity * (1 - discount_pct / 100)
    ) AS minimum_net_value,

    MAX(
        unit_price * quantity * (1 - discount_pct / 100)
    ) AS maximum_net_value

FROM shop.order_items;


-- Checking the payments table for missing values.
-- Payment IDs, order IDs, methods, statuses and amounts
-- are important when validating transaction records.

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE payment_id IS NULL
    ) AS missing_payment_id,

    COUNT(*) FILTER (
        WHERE order_id IS NULL
    ) AS missing_order_id,

    COUNT(*) FILTER (
        WHERE payment_method IS NULL
    ) AS missing_payment_method,

    COUNT(*) FILTER (
        WHERE payment_status IS NULL
    ) AS missing_payment_status,

    COUNT(*) FILTER (
        WHERE amount IS NULL
    ) AS missing_amount,

    COUNT(*) FILTER (
        WHERE transaction_ref IS NULL
    ) AS missing_transaction_ref,

    COUNT(*) FILTER (
        WHERE paid_at IS NULL
    ) AS missing_paid_at

FROM shop.payments;


-- Checking whether any payment ID appears more than once.
-- Each payment record should have its own unique identifier.

SELECT
    payment_id,
    COUNT(*) AS number_of_occurrences

FROM shop.payments

GROUP BY payment_id

HAVING COUNT(*) > 1

ORDER BY number_of_occurrences DESC;


-- Checking whether every payment is linked to an existing order.
-- A payment should not reference an order that is missing
-- from the orders table.

SELECT
    p.payment_id,
    p.order_id

FROM shop.payments AS p

LEFT JOIN shop.orders AS o
    ON p.order_id = o.order_id

WHERE o.order_id IS NULL

ORDER BY p.payment_id;

-- Counting payment records by their original status.
-- This helps us identify the different payment outcomes
-- and any inconsistent capitalization or spelling.

SELECT
    payment_status,
    COUNT(*) AS number_of_payments

FROM shop.payments

GROUP BY payment_status

ORDER BY number_of_payments DESC;

-- Counting payments by payment method.
-- This helps us understand which payment channels are used
-- and identify inconsistent names in the source data.

SELECT
    payment_method,
    COUNT(*) AS number_of_payments

FROM shop.payments

GROUP BY payment_method

ORDER BY number_of_payments DESC;


-- Checking whether any transaction reference is reused.
-- We exclude NULL values because missing references cannot
-- be compared as actual transaction identifiers.

SELECT
    transaction_ref,
    COUNT(*) AS number_of_occurrences

FROM shop.payments

WHERE transaction_ref IS NOT NULL

GROUP BY transaction_ref

HAVING COUNT(*) > 1

ORDER BY number_of_occurrences DESC;


-- Inspecting all payments that share the same transaction reference.
-- We want to see whether they belong to different orders
-- and whether their amounts or payment statuses are identical.

SELECT
    payment_id,
    order_id,
    payment_method,
    payment_status,
    amount,
    transaction_ref,
    paid_at,
    created_at

FROM shop.payments

WHERE transaction_ref = 'TXN-DUPLICATE-REF'

ORDER BY payment_id;


-- Checking payment amounts for zero, negative and positive values.
-- This helps identify unusual financial records before
-- calculating payment totals in the data warehouse.

SELECT
    COUNT(*) AS total_records,

    COUNT(*) FILTER (
        WHERE amount = 0
    ) AS zero_amount_payments,

    COUNT(*) FILTER (
        WHERE amount < 0
    ) AS negative_amount_payments,

    COUNT(*) FILTER (
        WHERE amount > 0
    ) AS positive_amount_payments,

    MIN(amount) AS minimum_payment_amount,
    MAX(amount) AS maximum_payment_amount

FROM shop.payments;

-- Checking missing transaction references by payment status.
-- This helps us understand whether missing references are
-- associated with unsuccessful or incomplete transactions.

SELECT
    payment_status,

    COUNT(*) AS total_payments,

    COUNT(*) FILTER (
        WHERE transaction_ref IS NULL
    ) AS missing_transaction_references

FROM shop.payments

GROUP BY payment_status

ORDER BY total_payments DESC;

-- Checking missing payment timestamps by payment status.
-- Pending and failed payments may not have completion timestamps,
-- but successful and refunded payments need closer attention.

SELECT
    payment_status,

    COUNT(*) AS total_payments,

    COUNT(*) FILTER (
        WHERE paid_at IS NULL
    ) AS missing_paid_at,

    COUNT(*) FILTER (
        WHERE paid_at IS NOT NULL
    ) AS available_paid_at

FROM shop.payments

GROUP BY payment_status

ORDER BY total_payments DESC;

-- Comparing each payment amount with its associated order total.
-- Differences may be legitimate in cases of partial payments,
-- multiple payment attempts or refunds, so we will investigate them.

SELECT
    p.payment_id,
    p.order_id,
    p.payment_status,
    p.amount AS payment_amount,
    o.total_amount AS order_total,

    p.amount - o.total_amount AS amount_difference

FROM shop.payments AS p

JOIN shop.orders AS o
    ON p.order_id = o.order_id

WHERE p.amount <> o.total_amount

ORDER BY p.order_id, p.payment_id

LIMIT 20;

-- Reviewing all payment attempts for the eight orders with
-- a payment amount that differs from the recorded order total.
-- This helps us see whether there are multiple attempts per order.

SELECT
    p.order_id,
    p.payment_id,
    p.payment_status,
    p.amount AS payment_amount,
    o.total_amount AS order_total,

    COUNT(*) OVER (
        PARTITION BY p.order_id
    ) AS payments_for_order

FROM shop.payments AS p

JOIN shop.orders AS o
    ON p.order_id = o.order_id

WHERE p.order_id IN (175, 350, 525, 700, 875, 1050, 1225, 1400)

ORDER BY p.order_id, p.payment_id;


-- Comparing order totals, calculated item totals and payment amounts.
-- This helps us identify whether the ₦500 difference originates
-- from the order items or somewhere else in the transaction.

SELECT
    o.order_id,
    o.total_amount AS recorded_order_total,

    SUM(
        oi.quantity * oi.unit_price *
        (1 - oi.discount_pct / 100.0)
    ) AS calculated_items_total,

    p.amount AS payment_amount,

    o.total_amount -
    SUM(
        oi.quantity * oi.unit_price *
        (1 - oi.discount_pct / 100.0)
    ) AS order_items_difference,

    o.total_amount - p.amount AS payment_difference

FROM shop.orders AS o

JOIN shop.order_items AS oi
    ON o.order_id = oi.order_id

JOIN shop.payments AS p
    ON o.order_id = p.order_id

WHERE o.order_id IN (175, 350, 525, 700, 875, 1050, 1225, 1400)

GROUP BY
    o.order_id,
    o.total_amount,
    p.amount

ORDER BY o.order_id;


-- Reviewing the payment methods and timestamps for the eight
-- orders with a payment amount below the recorded order total.
-- This may reveal whether the difference is linked to a particular
-- payment channel or transaction pattern.

SELECT
    p.order_id,
    p.payment_id,
    p.payment_method,
    p.payment_status,
    p.amount,
    o.total_amount AS order_total,
    p.transaction_ref,
    p.paid_at,
    o.order_date

FROM shop.payments AS p

JOIN shop.orders AS o
    ON p.order_id = o.order_id

WHERE p.order_id IN (175, 350, 525, 700, 875, 1050, 1225, 1400)

ORDER BY p.order_id;


-- Checking the distribution of differences between order totals
-- and payment amounts across the entire payments table.
-- Grouping by the difference helps reveal repeated patterns.

SELECT
    o.total_amount - p.amount AS amount_difference,
    COUNT(*) AS number_of_payments

FROM shop.payments AS p

JOIN shop.orders AS o
    ON p.order_id = o.order_id

GROUP BY
    o.total_amount - p.amount

ORDER BY number_of_payments DESC;



-- Checking how many payment records are associated with each order.
-- Multiple payments may represent retries, split payments,
-- or separate transaction attempts, so we need to identify them.

SELECT
    order_id,
    COUNT(*) AS number_of_payments

FROM shop.payments

GROUP BY order_id

HAVING COUNT(*) > 1

ORDER BY number_of_payments DESC, order_id;


-- Summarising the number of payment records per order.
-- This helps us measure how common multiple payment attempts
-- are across the payments table.

SELECT
    number_of_payments,
    COUNT(*) AS number_of_orders

FROM (
    SELECT
        order_id,
        COUNT(*) AS number_of_payments

    FROM shop.payments

    GROUP BY order_id
) AS payment_counts

GROUP BY number_of_payments

ORDER BY number_of_payments;


-- Checking the status combinations for orders with two payment records.
-- This will help us see whether customers usually had a failed
-- attempt followed by a successful payment, or another pattern.

SELECT
    p1.payment_status AS first_payment_status,
    p2.payment_status AS second_payment_status,
    COUNT(*) AS number_of_orders

FROM shop.payments p1

JOIN shop.payments p2
    ON p1.order_id = p2.order_id
   AND p1.payment_id < p2.payment_id

GROUP BY
    p1.payment_status,
    p2.payment_status

ORDER BY number_of_orders DESC;


-- Comparing successful and failed payment amounts for orders
-- that have two payment records.
-- This helps us identify whether the retry was for the same amount.

SELECT
    COUNT(*) AS total_orders_with_two_payments,

    COUNT(*) FILTER (
        WHERE successful.amount = failed.amount
    ) AS same_amount,

    COUNT(*) FILTER (
        WHERE successful.amount <> failed.amount
    ) AS different_amount

FROM shop.payments successful

JOIN shop.payments failed
    ON successful.order_id = failed.order_id

WHERE successful.payment_status = 'successful'
  AND failed.payment_status = 'failed';


-- Reviewing the eight payment records whose amounts differ
-- from their corresponding order totals.
-- We are checking the order amount, payment amount and difference
-- without changing any source records.

SELECT
    p.payment_id,
    p.order_id,
    p.payment_method,
    p.payment_status,
    o.total_amount AS order_total,
    p.amount AS payment_amount,
    o.total_amount - p.amount AS difference

FROM shop.payments p

JOIN shop.orders o
    ON p.order_id = o.order_id

WHERE p.amount <> o.total_amount

ORDER BY p.order_id;


-- Checking whether an order contains repeated payment details.
-- We compare the payment method, amount and status within each order
-- to identify records that may be exact duplicates.

SELECT
    order_id,
    payment_method,
    payment_status,
    amount,
    COUNT(*) AS repeated_records

FROM shop.payments

GROUP BY
    order_id,
    payment_method,
    payment_status,
    amount

HAVING COUNT(*) > 1

ORDER BY order_id;


-- PRODUCTS TABLE PROFILING
-- This section examines the products table to understand the
-- available product information and identify possible data quality
-- issues such as missing values, duplicate records and invalid prices.
-- The aim is to assess the data before using it in the data warehouse.


-- PRODUCTS TABLE PROFILING
-- Starting with a basic check of the products table.
-- We want to know how many products are recorded and whether
-- any important product information is missing.

SELECT
    COUNT(*) AS total_products,

    -- Check for missing product IDs
    COUNT(*) FILTER (
        WHERE product_id IS NULL
    ) AS missing_product_ids,

    -- Check for products without names
    COUNT(*) FILTER (
        WHERE product_name IS NULL OR TRIM(product_name) = ''
    ) AS missing_product_names,

    -- Check for missing SKU codes
    COUNT(*) FILTER (
        WHERE sku IS NULL OR TRIM(sku) = ''
    ) AS missing_skus,

    -- Check for missing category IDs
    COUNT(*) FILTER (
        WHERE category_id IS NULL
    ) AS missing_category_ids,

    -- Check for missing unit prices
    COUNT(*) FILTER (
        WHERE unit_price IS NULL
    ) AS missing_unit_prices,

    -- Check for missing cost prices
    COUNT(*) FILTER (
        WHERE cost_price IS NULL
    ) AS missing_cost_prices

FROM shop.products;

-- Checking product prices to identify unusual values.
-- Product prices should normally be greater than zero,
-- so we want to identify any zero or negative amounts.

SELECT
    COUNT(*) FILTER (
        WHERE unit_price <= 0
    ) AS invalid_unit_prices,

    COUNT(*) FILTER (
        WHERE cost_price <= 0
    ) AS invalid_cost_prices,

    MIN(unit_price) AS lowest_unit_price,
    MAX(unit_price) AS highest_unit_price,

    MIN(cost_price) AS lowest_cost_price,
    MAX(cost_price) AS highest_cost_price

FROM shop.products;


-- Checking for duplicate SKU codes in the products table.
-- Each product should have a unique SKU so that products
-- can be identified correctly without confusion.

SELECT
    sku,
    COUNT(*) AS number_of_products

FROM shop.products

GROUP BY sku

HAVING COUNT(*) > 1;


-- Checking whether all products are linked to valid categories.
-- A product should reference a category that actually exists
-- in the categories table.

SELECT
    COUNT(*) AS products_with_invalid_categories

FROM shop.products p

LEFT JOIN shop.categories c
    ON p.category_id = c.category_id

WHERE c.category_id IS NULL;


-- CATEGORIES TABLE PROFILING
-- Checking the available product categories and their descriptions.
-- This helps us identify missing information and understand
-- how products are grouped in the source database.

SELECT *
FROM shop.categories
ORDER BY category_id;

-- Checking the actual column names in the categories table.
-- This helps us use the correct field names in our quality checks.

SELECT
    column_name,
    data_type

FROM information_schema.columns

WHERE table_schema = 'shop'
  AND table_name = 'categories'

ORDER BY ordinal_position;


-- CATEGORIES TABLE: BASIC DATA QUALITY CHECK
-- Checking for missing category information and duplicate records.
-- Each category should have a unique ID and category name.

SELECT
    COUNT(*) AS total_categories,

    -- Check for missing category IDs
    COUNT(*) FILTER (
        WHERE category_id IS NULL
    ) AS missing_category_ids,

    -- Check for missing or empty category names
    COUNT(*) FILTER (
        WHERE category_name IS NULL
           OR TRIM(category_name) = ''
    ) AS missing_category_names,

    -- Check for missing descriptions
    COUNT(*) FILTER (
        WHERE description IS NULL
           OR TRIM(description) = ''
    ) AS missing_descriptions,

    -- Count unique category IDs and names
    COUNT(DISTINCT category_id) AS unique_category_ids,
    COUNT(DISTINCT LOWER(TRIM(category_name))) AS unique_category_names

FROM shop.categories;


-- ADDRESSES TABLE PROFILING
-- Checking the total number of addresses and looking for missing
-- information in important address fields.
-- This helps us identify incomplete customer delivery addresses.

SELECT
    COUNT(*) AS total_addresses,

    COUNT(*) FILTER (
        WHERE address_id IS NULL
    ) AS missing_address_ids,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_ids,

    COUNT(*) FILTER (
        WHERE address_line IS NULL OR TRIM(address_line) = ''
    ) AS missing_address_lines,

    COUNT(*) FILTER (
        WHERE city IS NULL OR TRIM(city) = ''
    ) AS missing_cities,

    COUNT(*) FILTER (
        WHERE state IS NULL OR TRIM(state) = ''
    ) AS missing_states,

    COUNT(*) FILTER (
        WHERE country IS NULL OR TRIM(country) = ''
    ) AS missing_countries

FROM shop.addresses;


-- Checking that address IDs are unique and every address
-- is linked to a customer who exists in the customers table.

SELECT
    COUNT(*) AS total_addresses,
    COUNT(DISTINCT address_id) AS unique_address_ids,

    COUNT(*) FILTER (
        WHERE c.customer_id IS NULL
    ) AS invalid_customer_references

FROM shop.addresses a
LEFT JOIN shop.customers c
    ON a.customer_id = c.customer_id;

-- Checking the different address types and default-address settings.
-- This helps us understand how customer addresses are classified.

SELECT
    address_type,
    is_default,
    COUNT(*) AS total_records
FROM shop.addresses
GROUP BY address_type, is_default
ORDER BY address_type, is_default;

