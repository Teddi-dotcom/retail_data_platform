SELECT
    order_item_id,
    order_id,
    product_id,
    CAST(quantity AS INTEGER) AS quantity,
    CAST(unit_price AS NUMERIC) AS unit_price,
    CAST(discount_pct AS NUMERIC) AS discount_pct,
    created_at,
    updated_at
FROM {{ source('shop', 'order_items') }}