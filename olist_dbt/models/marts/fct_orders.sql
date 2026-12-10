-- Table de faits : une ligne par commande, avec ses montants, délais et avis
WITH orders AS (
    SELECT *
    FROM {{ ref('int_orders_enriched') }}
)

SELECT
    order_id,
    customer_id,
    customer_unique_id,
    order_status,
    order_purchased_at,
    DATE(order_purchased_at)    AS order_date,
    order_delivered_customer_at,
    order_estimated_delivery_at,
    delivery_days,
    delivery_delay_days,
    is_delivered_late,
    nb_items,
    nb_sellers,
    items_value,
    freight_value,
    total_payment_value,
    nb_payments,
    max_installments,
    avg_review_score
FROM orders