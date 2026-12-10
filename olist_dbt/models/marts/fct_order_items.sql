-- Table de faits : une ligne par article commandé
-- Matérialisée en incrémental : seules les nouvelles commandes sont ajoutées à chaque run
{{ config(
    materialized='incremental',
    unique_key=['order_id', 'order_item_id']
) }}

WITH order_items AS (
    SELECT *
    FROM {{ ref('int_order_items_joined') }}
),

orders AS (
    SELECT order_id, customer_unique_id, order_purchased_at, order_status
    FROM {{ ref('int_orders_enriched') }}
),

final AS (
    SELECT
        oi.order_id,
        oi.order_item_id,
        oi.product_id,
        oi.seller_id,
        o.customer_unique_id,
        o.order_status,
        o.order_purchased_at,
        oi.shipping_limit_at,
        oi.price,
        oi.freight_value,
        oi.total_item_value
    FROM order_items oi
    LEFT JOIN orders o
        ON oi.order_id = o.order_id
)

SELECT *
FROM final

{% if is_incremental() %}
-- Lors des runs suivants, on ne garde que les commandes plus récentes que la dernière déjà chargée
WHERE order_purchased_at > (SELECT MAX(order_purchased_at) FROM {{ this }})
{% endif %}