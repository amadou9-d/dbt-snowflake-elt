-- Agrégation des paiements : une ligne par commande
WITH payments AS (
    SELECT *
    FROM {{ ref('stg_olist_order_payments') }}
),

aggregated AS (
    SELECT
        order_id,
        COUNT(*)                     AS nb_payments,           -- nombre de paiements
        SUM(payment_value)           AS total_payment_value,   -- montant total payé
        MAX(payment_installments)    AS max_installments,      -- nombre max d'échéances
        COUNT(DISTINCT payment_type) AS nb_payment_types       -- nombre de moyens de paiement différents
    FROM payments
    GROUP BY order_id
)

SELECT *
    FROM aggregated