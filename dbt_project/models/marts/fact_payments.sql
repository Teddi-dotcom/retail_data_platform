SELECT
    p.payment_id,
    p.order_id,
    c.customer_key,
    d.date_key,
    p.payment_method,
    p.payment_status,
    p.amount,
    p.paid_at,
    p.updated_at,
    CASE
        WHEN p.payment_status = 'successful' THEN 1
        ELSE 0
    END AS is_successful
FROM {{ ref('stg_payments') }} AS p
LEFT JOIN {{ ref('stg_orders') }} AS o
    ON p.order_id = o.order_id
LEFT JOIN {{ ref('dim_customer') }} AS c
    ON o.customer_id = c.customer_id
LEFT JOIN {{ ref('dim_date') }} AS d
    ON o.order_date::DATE = d.date_day