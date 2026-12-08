-- QUESTION 1
-- Monthly revenue and month-on-month growth

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', d.date_day)::DATE AS month,
        SUM(f.net_sales) AS revenue
    FROM analytics.fact_order_items AS f
    JOIN analytics.dim_date AS d
        ON f.date_key = d.date_key
    WHERE f.order_status = 'completed'
    GROUP BY DATE_TRUNC('month', d.date_day)
),

revenue_comparison AS (
    SELECT
        month,
        revenue,
        LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly_revenue
)

SELECT
    month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(previous_revenue, 2) AS previous_month_revenue,
    ROUND(revenue - previous_revenue, 2) AS revenue_change,
    ROUND(
        (revenue - previous_revenue) * 100.0
        / NULLIF(previous_revenue, 0), 2
    ) AS growth_pct
FROM revenue_comparison
ORDER BY month;

-- Interpretation: Monthly revenue generally increased between January and August 2026, despite declines in March and May.


-- QUESTION 2
-- Top five products by revenue within each category

WITH product_revenue AS (
    SELECT
        p.category_name,
        p.product_id,
        p.product_name,
        SUM(f.net_sales) AS revenue
    FROM analytics.fact_order_items AS f
    JOIN analytics.dim_product AS p
        ON f.product_key = p.product_key
    WHERE f.order_status = 'completed'
    GROUP BY
        p.category_name,
        p.product_id,
        p.product_name
),

ranked_products AS (
    SELECT
        category_name,
        product_name,
        revenue,
        ROW_NUMBER() OVER (
            PARTITION BY category_name
            ORDER BY revenue DESC, product_id
        ) AS product_rank
    FROM product_revenue
)

SELECT
    category_name,
    product_name,
    ROUND(revenue, 2) AS total_revenue,
    product_rank
FROM ranked_products
WHERE product_rank <= 5
ORDER BY category_name, product_rank;

-- Interpretation: Perfume Spray and Paperback Novel generated the highest revenue in Beauty & Personal Care and Books & Stationery, respectively.


-- QUESTION 3
-- Customer lifetime value and customer classification

WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.customer_name,
        COALESCE(SUM(f.net_sales), 0) AS lifetime_value
    FROM analytics.dim_customer AS c
    LEFT JOIN analytics.fact_order_items AS f
        ON c.customer_key = f.customer_key
        AND f.order_status = 'completed'
    GROUP BY
        c.customer_id,
        c.customer_name
),

customer_ranking AS (
    SELECT
        customer_id,
        customer_name,
        lifetime_value,
        NTILE(3) OVER (
            ORDER BY lifetime_value DESC, customer_id
        ) AS tier
    FROM customer_revenue
)

SELECT
    customer_id,
    customer_name,
    ROUND(lifetime_value, 2) AS lifetime_value,
    CASE
        WHEN tier = 1 THEN 'Gold'
        WHEN tier = 2 THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier
FROM customer_ranking
ORDER BY lifetime_value DESC, customer_id;

-- Interpretation: Halima Salami recorded the highest customer lifetime value of 622,750.00 and was classified in the Gold tier.


-- QUESTION 4
-- Payment success rate by payment method

SELECT
    payment_method,
    COUNT(*) AS total_payments,
    SUM(
        CASE
            WHEN payment_status = 'successful' THEN 1
            ELSE 0
        END
    ) AS successful_payments,
    ROUND(
        SUM(
            CASE
                WHEN payment_status = 'successful' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS success_rate_pct
FROM analytics.fact_payments
GROUP BY payment_method
ORDER BY success_rate_pct DESC;

-- Interpretation: Pay on delivery recorded the highest payment success rate of 79.55%, while card payments recorded the lowest at 75.26%.


-- QUESTION 5
-- Monthly new versus returning customers

WITH customer_orders AS (
    SELECT DISTINCT
        customer_key,
        order_id,
        date_key
    FROM analytics.fact_order_items
    WHERE order_status = 'completed'
),

monthly_customers AS (
    SELECT DISTINCT
        c.customer_key,
        DATE_TRUNC('month', d.date_day)::DATE AS month
    FROM customer_orders AS c
    JOIN analytics.dim_date AS d
        ON c.date_key = d.date_key
),

first_purchase AS (
    SELECT
        customer_key,
        MIN(month) AS first_month
    FROM monthly_customers
    GROUP BY customer_key
)

SELECT
    m.month,
    COUNT(*) AS total_customers,
    SUM(
        CASE
            WHEN m.month = f.first_month THEN 1
            ELSE 0
        END
    ) AS new_customers,
    SUM(
        CASE
            WHEN m.month > f.first_month THEN 1
            ELSE 0
        END
    ) AS returning_customers
FROM monthly_customers AS m
JOIN first_purchase AS f
    ON m.customer_key = f.customer_key
GROUP BY m.month
ORDER BY m.month;

-- Interpretation: Returning customers began to outnumber new customers in June 2026 and continued increasing through September.