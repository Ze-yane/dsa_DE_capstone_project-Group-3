{{ config(
    materialized='incremental',
    unique_key='sales_key'
) }}

SELECT
    sales_key,
    order_id,
    order_item_id,
    customer_key,
    product_key,
    date_key,
    address_key,
    order_key,
    quantity,
    unit_price,
    discount_pct,
    sales_amount
FROM public.fact_sales

{% if is_incremental() %}
WHERE sales_key NOT IN (
    SELECT sales_key FROM {{ this }}
)
{% endif %}