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