-- Snapshot des commandes : historise chaque changement de statut
-- Stratégie "check" : une nouvelle version est créée dès que order_status change
{% snapshot orders_snapshot %}

{{
    config(
        unique_key='order_id',
        strategy='check',
        check_cols=['order_status']
    )
}}

SELECT
    order_id,
    customer_id,
    order_status,
    order_purchased_at,
    order_approved_at,
    order_delivered_carrier_at
FROM {{ ref('stg_olist_orders') }}

{% endsnapshot %}