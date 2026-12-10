-- Staging des commandes : renommage, typage des dates, aucune jointure
WITH source AS
(
    SELECT *
    FROM {{ source('olist_raw', 'olist_orders') }}

),

renamed AS
(
    SELECT
        order_id,
        customer_id,
        order_status,
        TRY_TO_TIMESTAMP(order_purchase_timestamp)      AS order_purchased_at,
        TRY_TO_TIMESTAMP(order_approved_at)             AS order_approved_at,
        TRY_TO_TIMESTAMP(order_delivered_carrier_date)  AS order_delivered_carrier_at,
        TRY_TO_TIMESTAMP(order_delivered_customer_date) AS order_delivered_customer_at,
        TRY_TO_TIMESTAMP(order_estimated_delivery_date) AS order_estimated_delivery_at
    FROM source
)

SELECT *
    FROM renamed