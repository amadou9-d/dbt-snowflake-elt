-- Commandes enrichies : une ligne par commande avec client, articles, paiements, avis et délais
WITH orders AS (
    SELECT *
    FROM {{ ref('stg_olist_orders') }}
),

customers AS (
    SELECT *
    FROM {{ ref('stg_olist_customers') }}
),

payments AS (
    SELECT *
    FROM {{ ref('int_payments_aggregated') }}
),

-- Agrégation des articles par commande
items AS (
    SELECT
        order_id,
        COUNT(*)               AS nb_items,
        COUNT(DISTINCT seller_id) AS nb_sellers,
        SUM(price)             AS items_value,
        SUM(freight_value)     AS freight_value
    FROM {{ ref('int_order_items_joined') }}
    GROUP BY order_id
),

-- Agrégation des avis par commande (quelques commandes ont plusieurs avis)
reviews AS (
    SELECT
        order_id,
        AVG(review_score)      AS avg_review_score
    FROM {{ ref('stg_olist_order_reviews') }}
    GROUP BY order_id
),

enriched AS (
    SELECT
        o.order_id,
        o.customer_id,
        c.customer_unique_id,
        c.customer_city,
        c.customer_state,
        o.order_status,
        o.order_purchased_at,
        o.order_delivered_customer_at,
        o.order_estimated_delivery_at,

        -- Délais de livraison
        DATEDIFF('day', o.order_purchased_at, o.order_delivered_customer_at)          AS delivery_days,
        DATEDIFF('day', o.order_estimated_delivery_at, o.order_delivered_customer_at) AS delivery_delay_days,
        CASE
            WHEN o.order_delivered_customer_at IS NULL THEN NULL
            WHEN o.order_delivered_customer_at > o.order_estimated_delivery_at THEN TRUE
            ELSE FALSE
        END                                                                            AS is_delivered_late,

        -- Articles
        COALESCE(i.nb_items, 0)       AS nb_items,
        COALESCE(i.nb_sellers, 0)     AS nb_sellers,
        COALESCE(i.items_value, 0)    AS items_value,
        COALESCE(i.freight_value, 0)  AS freight_value,

        -- Paiements
        COALESCE(p.total_payment_value, 0) AS total_payment_value,
        p.nb_payments,
        p.max_installments,

        -- Avis
        r.avg_review_score
    FROM orders o
    LEFT JOIN customers c ON o.customer_id = c.customer_id
    LEFT JOIN items     i ON o.order_id = i.order_id
    LEFT JOIN payments  p ON o.order_id = p.order_id
    LEFT JOIN reviews   r ON o.order_id = r.order_id
)

SELECT *
    FROM enriched