WITH source AS (
    SELECT *
    FROM {{ source('olist_raw', 'olist_order_payments') }}
),

renamed AS (
    SELECT
        order_id,
        TRY_TO_NUMBER(payment_sequential)         AS payment_sequential,
        payment_type,
        TRY_TO_NUMBER(payment_installments)       AS payment_installments,
        TRY_TO_DECIMAL(payment_value, 10, 2)      AS payment_value
    FROM source
)

SELECT *
FROM renamed