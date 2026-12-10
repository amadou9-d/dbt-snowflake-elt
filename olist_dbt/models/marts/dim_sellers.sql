-- Dimension vendeurs : localisation et statistiques de vente
WITH sellers AS (
    SELECT *
    FROM {{ ref('stg_olist_sellers') }}
),

seller_stats AS (
    SELECT
        seller_id,
        COUNT(DISTINCT order_id)    AS nb_orders,
        COUNT(*)                    AS nb_items_sold,
        SUM(price)                  AS total_revenue
    FROM {{ ref('int_order_items_joined') }}
    GROUP BY seller_id
)

SELECT
    s.seller_id,
    s.seller_zip_code_prefix,
    s.seller_city,
    s.seller_state,
    COALESCE(st.nb_orders, 0)       AS nb_orders,
    COALESCE(st.nb_items_sold, 0)   AS nb_items_sold,
    COALESCE(st.total_revenue, 0)   AS total_revenue
FROM sellers s
LEFT JOIN seller_stats st
    ON s.seller_id = st.seller_id