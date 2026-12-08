SELECT
    MD5(customer_id::TEXT) AS customer_key,
    customer_id,
    first_name,
    last_name,
    CONCAT_WS(' ', first_name, last_name) AS customer_name,
    email,
    signup_date,
    is_active
FROM {{ ref('stg_customers') }}