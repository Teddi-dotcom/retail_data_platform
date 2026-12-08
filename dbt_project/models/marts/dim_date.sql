WITH dates AS (
    SELECT GENERATE_SERIES(
        MIN(order_date::DATE)::TIMESTAMP,
        MAX(order_date::DATE)::TIMESTAMP,
        INTERVAL '1 day'
    )::DATE AS date_day
    FROM {{ ref('stg_orders') }}
)

SELECT
    TO_CHAR(date_day, 'YYYYMMDD')::INTEGER AS date_key,
    date_day,
    EXTRACT(YEAR FROM date_day)::INTEGER AS year,
    EXTRACT(QUARTER FROM date_day)::INTEGER AS quarter,
    EXTRACT(MONTH FROM date_day)::INTEGER AS month,
    TO_CHAR(date_day, 'FMMonth') AS month_name,
    EXTRACT(DAY FROM date_day)::INTEGER AS day,
    TO_CHAR(date_day, 'FMDay') AS day_name
FROM dates