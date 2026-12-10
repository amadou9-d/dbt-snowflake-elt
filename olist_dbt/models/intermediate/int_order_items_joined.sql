-- Articles de commande enrichis : produit, catégorie traduite et vendeur
WITH order_items AS (
    SELECT *
    FROM {{ ref('stg_olist_order_items') }}
),

products AS (
    SELECT *
    FROM {{ ref('stg_olist_products') }}
),

category_translation AS (
    SELECT *
    FROM {{ ref('product_category_name_translation') }}   -- le seed
),

sellers AS (
    SELECT *
    FROM {{ ref('stg_olist_sellers') }}
),

joined AS (
    SELECT
        oi.order_id,
        oi.order_item_id,
        oi.product_id,
        oi.seller_id,
        oi.shipping_limit_at,
        oi.price,
        oi.freight_value,
        oi.price + oi.freight_value                AS total_item_value,   -- prix + frais de port
        COALESCE(ct.product_category_name_english,
                 p.product_category_name,
                 'unknown')                        AS product_category,   -- catégorie en anglais
        p.product_weight_g,
        s.seller_city,
        s.seller_state
    FROM order_items oi
    LEFT JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    LEFT JOIN sellers s
        ON oi.seller_id = s.seller_id
)

SELECT *
    FROM joined