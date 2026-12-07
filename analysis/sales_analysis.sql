
-- 1. IDENTIFY THE TOP-SELLING PRODUCTS
-- This query ranks products by the total quantity sold.

SELECT
    dp.product_name,
    SUM(fs.quantity) AS total_quantity_sold,
    ROUND(SUM(fs.sales_amount), 2) AS total_revenue
FROM fact_sales fs
JOIN dim_product dp
    ON fs.product_key = dp.product_key
GROUP BY dp.product_name
ORDER BY total_quantity_sold DESC
LIMIT 10;

-- 2. IDENTIFY PRODUCTS GENERATING THE HIGHEST REVENUE

SELECT
    dp.product_name,
    SUM(fs.quantity) AS total_quantity_sold,
    ROUND(SUM(fs.sales_amount), 2) AS total_revenue
FROM fact_sales fs
JOIN dim_product dp
    ON fs.product_key = dp.product_key
GROUP BY dp.product_name
ORDER BY total_revenue DESC
LIMIT 10;


-- 3. ANALYSE REVENUE BY PRODUCT CATEGORY

SELECT
    dp.category_name,
    COUNT(DISTINCT dp.product_key) AS number_of_products,
    SUM(fs.quantity) AS total_quantity_sold,
    ROUND(SUM(fs.sales_amount), 2) AS total_revenue
FROM fact_sales fs
JOIN dim_product dp
    ON fs.product_key = dp.product_key
GROUP BY dp.category_name
ORDER BY total_revenue DESC;



-- Checking how the business performed each month
-- This helps us see which months had more orders and higher sales.

SELECT
    dd.year,
    dd.month,
    dd.month_name,
    COUNT(DISTINCT fs.order_id) AS total_orders,
    SUM(fs.quantity) AS total_quantity_sold,
    ROUND(SUM(fs.sales_amount), 2) AS total_revenue
FROM fact_sales fs
JOIN dim_date dd
    ON fs.date_key = dd.date_key
GROUP BY
    dd.year,
    dd.month,
    dd.month_name
ORDER BY
    dd.year,
    dd.month;



-- Finding the customers who have spent the most money
-- This helps us identify the business's highest-value customers.

SELECT
    dc.customer_key,
    dc.first_name,
    dc.last_name,
    COUNT(DISTINCT fs.order_id) AS total_orders,
    ROUND(SUM(fs.sales_amount), 2) AS total_spent
FROM fact_sales fs
JOIN dim_customer dc
    ON fs.customer_key = dc.customer_key
GROUP BY
    dc.customer_key,
    dc.first_name,
    dc.last_name
ORDER BY total_spent DESC
LIMIT 10;



-- Checking the different order statuses
-- This helps us understand how orders are progressing in the business.

SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM dim_order
GROUP BY order_status
ORDER BY total_orders DESC;



-- Checking which payment methods customers use most
-- This helps us understand customer payment preferences.

SELECT
    payment_method,
    COUNT(*) AS total_payments,
    ROUND(SUM(amount), 2) AS total_amount,
    COUNT(*) FILTER (
        WHERE payment_status = 'successful'
    ) AS successful_payments
FROM fact_payments
GROUP BY payment_method
ORDER BY total_payments DESC;



-- Comparing how often each payment method is successful
-- This helps us see which payment methods have better success rates.

SELECT
    payment_method,
    COUNT(*) AS total_payments,
    COUNT(*) FILTER (
        WHERE payment_status = 'successful'
    ) AS successful_payments,
    ROUND(
        COUNT(*) FILTER (
            WHERE payment_status = 'successful'
        ) * 100.0 / COUNT(*),
        2
    ) AS success_rate
FROM fact_payments
GROUP BY payment_method
ORDER BY success_rate DESC;


-- Comparing the recorded order totals with the value of their items
-- This helps us identify orders where the two amounts do not match.

SELECT
    d_order.order_id,
    d_order.order_status,
    ROUND(SUM(fs.sales_amount), 2) AS calculated_item_total,
    ROUND(SUM(fs.sales_amount) - 0, 2) AS sales_value
FROM fact_sales fs
JOIN dim_order d_order
    ON fs.order_key = d_order.order_key
GROUP BY
    d_order.order_id,
    d_order.order_status
ORDER BY d_order.order_id
LIMIT 10;




-- Checking how many customers make repeat purchases
-- This helps us compare customers who order once with those who return.

WITH customer_orders AS (
    SELECT
        customer_key,
        COUNT(DISTINCT order_id) AS total_orders
    FROM fact_sales
    GROUP BY customer_key
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-time customer'
        ELSE 'Repeat customer'
    END AS customer_type,
    COUNT(*) AS number_of_customers
FROM customer_orders
GROUP BY
    CASE
        WHEN total_orders = 1 THEN 'One-time customer'
        ELSE 'Repeat customer'
    END
ORDER BY number_of_customers DESC;



-- Finding out how much customers spend on an average order
-- This helps us understand the average value of each purchase.

SELECT
    COUNT(*) AS total_orders,
    ROUND(AVG(order_total), 2) AS average_order_value,
    ROUND(MIN(order_total), 2) AS lowest_order_value,
    ROUND(MAX(order_total), 2) AS highest_order_value
FROM (
    SELECT
        order_id,
        SUM(sales_amount) AS order_total
    FROM fact_sales
    GROUP BY order_id
) AS order_values;


