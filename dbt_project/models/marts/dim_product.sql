SELECT
    MD5(p.product_id::TEXT) AS product_key,
    p.product_id,
    p.sku,
    p.product_name,
    c.category_name,
    p.unit_price,
    p.cost_price,
    p.is_active
FROM {{ ref('stg_products') }} AS p
LEFT JOIN {{ ref('stg_categories') }} AS c
    ON p.category_id = c.category_id