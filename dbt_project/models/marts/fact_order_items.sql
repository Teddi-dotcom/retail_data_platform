{{ config(
    materialized='incremental',
    unique_key='order_item_id',
    incremental_strategy='delete+insert'
) }}

SELECT
    oi.order_item_id,
    oi.order_id,
    c.customer_key,
    p.product_key,
    d.date_key,
    o.status AS order_status,
    oi.quantity,
    oi.unit_price,
    oi.discount_pct,
    oi.quantity * oi.unit_price AS gross_sales,
    oi.quantity * oi.unit_price *
        (oi.discount_pct / 100.0) AS discount_amount,
    oi.quantity * oi.unit_price *
        (1 - oi.discount_pct / 100.0) AS net_sales,
    GREATEST(oi.updated_at, o.updated_at) AS updated_at

FROM {{ ref('stg_order_items') }} AS oi

JOIN {{ ref('stg_orders') }} AS o
    ON oi.order_id = o.order_id

LEFT JOIN {{ ref('dim_customer') }} AS c
    ON o.customer_id = c.customer_id

LEFT JOIN {{ ref('dim_product') }} AS p
    ON oi.product_id = p.product_id

LEFT JOIN {{ ref('dim_date') }} AS d
    ON o.order_date::DATE = d.date_day

{% if is_incremental() %}

WHERE GREATEST(oi.updated_at, o.updated_at) >= (
    SELECT COALESCE(MAX(updated_at), '1970-01-01')
    FROM {{ this }}
)

{% endif %}