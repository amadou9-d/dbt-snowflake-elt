-- Dimension produits : caractéristiques et catégorie traduite en anglais
WITH products AS (
    SELECT *
    FROM {{ ref('stg_olist_products') }}
),

category_translation AS (
    SELECT *
    FROM {{ ref('product_category_name_translation') }}
)

SELECT
    p.product_id,
    p.product_category_name                           AS product_category_name_pt,
    COALESCE(ct.product_category_name_english,
             p.product_category_name,
             'unknown')                               AS product_category,
    p.product_name_length,
    p.product_description_length,
    p.product_photos_qty,
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm
FROM products p
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name