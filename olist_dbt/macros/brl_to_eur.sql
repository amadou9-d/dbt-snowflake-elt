-- Convertit un montant en réals brésiliens (BRL) en euros (EUR)
-- Le taux est une variable du projet, modifiable dans dbt_project.yml
{% macro brl_to_eur(column_name) %}
    ROUND({{ column_name }} * {{ var('brl_to_eur_rate') }}, 2)
{% endmacro %}