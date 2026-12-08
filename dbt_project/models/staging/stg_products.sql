SELECT
    product_id,
    category_id,
    TRIM(sku) AS sku,
    TRIM(product_name) AS product_name,
    CAST(unit_price AS NUMERIC) AS unit_price,
    CAST(cost_price AS NUMERIC) AS cost_price,
    is_active,
    created_at,
    updated_at
FROM {{ source('shop', 'products') }}