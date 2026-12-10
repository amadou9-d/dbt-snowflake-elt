-- Dimension clients : une ligne par client réel (customer_unique_id)
WITH orders AS (
    SELECT *
    FROM {{ ref('int_orders_enriched') }}
),

-- Localisation du client lors de sa commande la plus récente
latest_location AS (
    SELECT
        customer_unique_id,
        customer_city,
        customer_state
    FROM orders
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_unique_id
        ORDER BY order_purchased_at DESC
    ) = 1
),

customer_stats AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id)    AS nb_orders,
        MIN(order_purchased_at)     AS first_order_at,
        MAX(order_purchased_at)     AS last_order_at,
        SUM(total_payment_value)    AS lifetime_value,
        AVG(avg_review_score)       AS avg_review_score
    FROM orders
    GROUP BY customer_unique_id
)

SELECT
    s.customer_unique_id,
    l.customer_city,
    l.customer_state,
    s.nb_orders,
    s.first_order_at,
    s.last_order_at,
    s.lifetime_value,
    s.avg_review_score,
    s.nb_orders > 1             AS is_repeat_customer
FROM customer_stats s
LEFT JOIN latest_location l
    ON s.customer_unique_id = l.customer_unique_id