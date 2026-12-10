-- Vérifie qu'aucun article n'a un prix ou des frais de port négatifs
SELECT *
FROM {{ ref('fct_order_items') }}
WHERE price < 0
   OR freight_value < 0