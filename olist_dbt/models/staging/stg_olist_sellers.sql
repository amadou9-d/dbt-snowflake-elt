WITH source AS (
    SELECT *
    FROM {{ source('olist_raw', 'olist_sellers') }}
),

renamed AS (
    SELECT
        seller_id,
        seller_zip_code_prefix,
        INITCAP(seller_city)                      AS seller_city,
        UPPER(seller_state)                       AS seller_state
    FROM source
)

SELECT *
FROM renamed