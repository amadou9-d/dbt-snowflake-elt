-- On se met en ADMIN pour créer l'infrastructure
USE ROLE ACCOUNTADMIN;

-- Création d'un warehouse dédié aux transformations dbt
CREATE WAREHOUSE IF NOT EXISTS TRANSFORM_WH
    WITH WAREHOUSE_SIZE = 'XSMALL'    -- la plus petite taille, suffisante pour le projet
    AUTO_SUSPEND = 60                 -- mise en pause après 60 s d'inactivité (économise les crédits)
    AUTO_RESUME = TRUE                -- redémarre automatiquement à la prochaine requête
    INITIALLY_SUSPENDED = TRUE;       -- créé en pause, ne consomme rien tant qu'il n'est pas utilisé

-- Création d'un rôle dédié à dbt
CREATE ROLE IF NOT EXISTS TRANSFORM;

-- Le rôle TRANSFORM est rattaché à SYSADMIN 
GRANT ROLE TRANSFORM TO ROLE SYSADMIN;

-- Droits du rôle sur le warehouse 
GRANT USAGE ON WAREHOUSE TRANSFORM_WH TO ROLE TRANSFORM;
GRANT OPERATE ON WAREHOUSE TRANSFORM_WH TO ROLE TRANSFORM;

-- Création de la base de données du projet et droits complets pour le rôle dbt
CREATE DATABASE IF NOT EXISTS OLIST;
GRANT ALL ON DATABASE OLIST TO ROLE TRANSFORM;
-- On attribue le rôle TRANSFORM à mon utilisateur
GRANT ROLE TRANSFORM TO USER AM98;

-- Espace de travail : on utilise désormais le rôle dbt, son warehouse et la base du projet
USE ROLE TRANSFORM;
USE WAREHOUSE TRANSFORM_WH;
USE DATABASE OLIST;

-- Création du schéma RAW (données brutes, avant transformation par dbt)
CREATE SCHEMA IF NOT EXISTS RAW;
USE SCHEMA RAW;


-- Chargement des tables brutes 

CREATE OR REPLACE TABLE RAW.OLIST_ORDERS (
    order_id VARCHAR,
    customer_id VARCHAR,
    order_status VARCHAR,
    order_purchase_timestamp VARCHAR,
    order_approved_at VARCHAR,
    order_delivered_carrier_date VARCHAR,
    order_delivered_customer_date VARCHAR,
    order_estimated_delivery_date VARCHAR
);

CREATE OR REPLACE TABLE RAW.OLIST_CUSTOMERS (
    customer_id VARCHAR,
    customer_unique_id VARCHAR,
    customer_zip_code_prefix VARCHAR,
    customer_city VARCHAR,
    customer_state VARCHAR
);

CREATE OR REPLACE TABLE RAW.OLIST_GEOLOCATION (
    geolocation_zip_code_prefix VARCHAR,
    geolocation_lat VARCHAR,
    geolocation_lng VARCHAR,
    geolocation_city VARCHAR,
    geolocation_state VARCHAR
);

CREATE OR REPLACE TABLE RAW.OLIST_ORDER_ITEMS (
    order_id VARCHAR,
    order_item_id VARCHAR,
    product_id VARCHAR,
    seller_id VARCHAR,
    shipping_limit_date VARCHAR,
    price VARCHAR,
    freight_value VARCHAR
);

CREATE OR REPLACE TABLE RAW.OLIST_ORDER_PAYMENTS (
    order_id VARCHAR,
    payment_sequential VARCHAR,
    payment_type VARCHAR,
    payment_installments VARCHAR,
    payment_value VARCHAR
);

CREATE OR REPLACE TABLE RAW.OLIST_ORDER_REVIEWS (
    review_id VARCHAR,
    order_id VARCHAR,
    review_score VARCHAR,
    review_comment_title VARCHAR,
    review_comment_message VARCHAR,
    review_creation_date VARCHAR,
    review_answer_timestamp VARCHAR
);

CREATE OR REPLACE TABLE RAW.OLIST_PRODUCTS (
    product_id VARCHAR,
    product_category_name VARCHAR,
    product_name_lenght VARCHAR,         
    product_description_lenght VARCHAR,   
    product_photos_qty VARCHAR,
    product_weight_g VARCHAR,
    product_length_cm VARCHAR,
    product_height_cm VARCHAR,
    product_width_cm VARCHAR
);

CREATE OR REPLACE TABLE RAW.OLIST_SELLERS (
    seller_id VARCHAR,
    seller_zip_code_prefix VARCHAR,
    seller_city VARCHAR,
    seller_state VARCHAR
);