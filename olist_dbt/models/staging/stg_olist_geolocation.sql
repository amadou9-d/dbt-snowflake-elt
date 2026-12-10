WITH source AS (
    SELECT *
    FROM {{ source('olist_raw', 'olist_geolocation') }}
),

renamed AS (
    SELECT
        geolocation_zip_code_prefix          AS zip_code_prefix,
        TRY_TO_DOUBLE(geolocation_lat)       AS latitude,
        TRY_TO_DOUBLE(geolocation_lng)       AS longitude,
        INITCAP(geolocation_city)            AS city,
        UPPER(geolocation_state)             AS state
    FROM source
)

SELECT *
FROM renamed