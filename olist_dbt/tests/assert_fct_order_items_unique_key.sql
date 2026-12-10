-- Vérifie qu'il n'existe aucun doublon sur la clé (order_id, order_item_id)
-- Le test échoue si cette requête renvoie au moins une ligne
SELECT
    order_id,
    order_item_id,
    COUNT(*) AS nb
FROM {{ ref('fct_order_items') }}
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1