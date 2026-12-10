# Pipeline ELT e-commerce : AWS S3, Snowflake et dbt

Pipeline ELT complet construit sur le dataset public **Olist** (e-commerce brésilien, environ 100 000 commandes entre 2016 et 2018). Les données brutes sont stockées sur **AWS S3**, chargées dans **Snowflake**, puis transformées, testées et documentées avec **dbt**, jusqu'à un modèle dimensionnel prêt pour l'analyse.

![Graphe de lignage dbt](docs/lineage.png)

---

## Objectif

Transformer des données transactionnelles brutes en un modèle analytique fiable, en appliquant les bonnes pratiques de l'analytics engineering :

1. **Ingestion** : stockage des fichiers sources sur S3 et chargement dans Snowflake
2. **Transformation en couches** : staging, intermediate et marts
3. **Modélisation dimensionnelle** : schéma en étoile (tables de faits et de dimensions)
4. **Qualité des données** : tests automatisés à chaque couche
5. **Documentation** : description des sources, modèles et colonnes, et graphe de lignage

---

## Stack technique

| Outil | Rôle |
|---|---|
| AWS S3 | Stockage des fichiers CSV bruts |
| AWS IAM | Utilisateur dédié en lecture seule pour Snowflake |
| Snowflake | Entrepôt de données (warehouse, rôles, stage S3, tables brutes) |
| dbt-core 1.12 / dbt-snowflake | Transformation, tests, snapshots et documentation |
| SQL / Jinja | Modèles, macros et tests personnalisés |
| Git / GitHub | Versionnement |

---

## Architecture

```
AWS S3 (8 fichiers CSV)
        │  stage Snowflake + COPY INTO
        ▼
Snowflake : OLIST.RAW            -> données brutes (colonnes en VARCHAR)
        │  source()
        ▼
STAGING      (vues)              -> renommage, typage, nettoyage (1 modèle par table source)
        │  ref()
        ▼
INTERMEDIATE (éphémère)          -> jointures et agrégations réutilisables
        │  ref()
        ▼
MARTS        (tables)            -> schéma en étoile pour l'analyse
```

En complément :

- **Seed** : table de traduction des catégories produits (portugais vers anglais)
- **Snapshot** : historisation des changements de statut des commandes (SCD type 2)
- **Macro** : conversion des montants de réals brésiliens (BRL) en euros

---

## Structure du projet

```
dbt-snowflake-elt/
├── requirements.txt
├── docs/
│   └── lineage.png                   # graphe de lignage généré par dbt docs
├── snowflake/
│   └── setup_snowflake.sql           # infrastructure Snowflake : warehouse, rôle, base, stage, tables RAW
└── olist_dbt/
    ├── dbt_project.yml
    ├── packages.yml
    ├── macros/
    │   └── brl_to_eur.sql
    ├── models/
    │   ├── staging/
    │   │   ├── _olist_sources.yml    # déclaration et tests des sources
    │   │   ├── _olist_models.yml     # documentation et tests du staging
    │   │   └── stg_olist_*.sql       # 8 modèles staging
    │   ├── intermediate/
    │   │   ├── int_payments_aggregated.sql
    │   │   ├── int_order_items_joined.sql
    │   │   └── int_orders_enriched.sql
    │   └── marts/
    │       ├── _marts_models.yml
    │       ├── fct_orders.sql
    │       ├── fct_order_items.sql
    │       ├── dim_customers.sql
    │       ├── dim_products.sql
    │       └── dim_sellers.sql
    ├── seeds/
    │   └── product_category_name_translation.csv
    ├── snapshots/
    │   └── orders_snapshot.sql
    └── tests/
        ├── assert_fct_order_items_unique_key.sql
        └── assert_no_negative_amounts.sql
```

---

## Modélisation

### Staging

Un modèle par table source : renommage des colonnes, conversion des types (dates, montants en `DECIMAL`, nombres) avec les fonctions `TRY_TO_*` de Snowflake, normalisation des villes et des États. Aucune jointure à ce niveau.

### Intermediate

- **`int_payments_aggregated`** : paiements agrégés à une ligne par commande
- **`int_order_items_joined`** : articles enrichis avec le produit, la catégorie traduite (seed) et le vendeur
- **`int_orders_enriched`** : une ligne par commande, avec le client, les articles, les paiements, les avis et les délais de livraison. Les tables à plusieurs lignes par commande sont agrégées avant la jointure, afin d'éviter la duplication des montants.

### Marts (schéma en étoile)

| Modèle | Type | Grain |
|---|---|---|
| `fct_orders` | Faits | une ligne par commande |
| `fct_order_items` | Faits (incrémental) | une ligne par article commandé |
| `dim_customers` | Dimension | une ligne par client réel (`customer_unique_id`) |
| `dim_products` | Dimension | une ligne par produit |
| `dim_sellers` | Dimension | une ligne par vendeur |

Quelques choix de modélisation :

- **`dim_customers`** repose sur `customer_unique_id` et non sur `customer_id` : dans Olist, un même client reçoit un nouveau `customer_id` à chaque commande. Ce choix permet d'identifier les clients récurrents (`is_repeat_customer`).
- **`fct_order_items`** est matérialisé en **incrémental** : seules les commandes plus récentes que la dernière déjà chargée sont ajoutées à chaque exécution.
- **`fct_orders`** inclut des indicateurs de livraison (`delivery_days`, `delivery_delay_days`, `is_delivered_late`).

---

## Qualité des données

Les tests sont appliqués à chaque couche :

- **Sources** : unicité et non-nullité des identifiants dès l'arrivée des données brutes
- **Staging** : `unique`, `not_null`, `accepted_values` (statuts de commande, notes de 1 à 5) et `relationships` (intégrité entre commandes, clients, articles, produits et vendeurs)
- **Marts** : clés primaires des faits et des dimensions, et intégrité des clés étrangères entre les tables de faits et leurs dimensions
- **Tests personnalisés** : unicité de la clé composite (`order_id`, `order_item_id`) et absence de montants négatifs

Toutes les commandes `dbt build` s'exécutent sans erreur.

---

## Lancer le projet

**1. Configurer Snowflake et S3**

- Déposer les 8 fichiers CSV du dataset Olist dans un bucket S3
- Créer un utilisateur IAM avec la politique `AmazonS3ReadOnlyAccess` et générer une clé d'accès
- Exécuter `snowflake/setup_snowflake.sql` dans Snowflake, en renseignant le nom du bucket et ses propres clés AWS dans la création du stage

**2. Installer l'environnement**

```powershell
git clone https://github.com/amadou9-d/dbt-snowflake-elt.git
cd dbt-snowflake-elt
python -m venv venv
.\venv\Scripts\activate
pip install -r requirements.txt
```

**3. Configurer la connexion dbt**

Créer le fichier `~/.dbt/profiles.yml` (il ne doit jamais être versionné) :

```yaml
olist_dbt:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: <identifiant_du_compte>
      user: <utilisateur>
      password: <mot_de_passe>
      role: TRANSFORM
      warehouse: TRANSFORM_WH
      database: OLIST
      schema: DEV
      threads: 4
```

**4. Construire et tester**

```powershell
cd olist_dbt
dbt deps
dbt debug
dbt build
dbt snapshot
```

**5. Générer la documentation**

```powershell
dbt docs generate
dbt docs serve
```

---

## Bonnes pratiques appliquées

- **Séparation des droits** : rôle `TRANSFORM` dédié à dbt, warehouse dédié avec mise en pause automatique après 60 secondes pour limiter la consommation de crédits
- **Sécurité** : identifiants Snowflake hors du dépôt, utilisateur AWS limité à la lecture seule, aucune clé dans le code versionné
- **Données brutes conservées telles quelles** : toutes les colonnes de la couche RAW en `VARCHAR`, le typage étant fait dans le staging
- **Réutilisabilité** : `source()` et `ref()` pour le lignage, macro et variable de projet pour le taux de change
- **Versions récentes** : syntaxe `data_tests:` et `arguments:` de dbt 1.12

---

## Pistes d'amélioration

- Remplacer les clés d'accès AWS par une **storage integration** Snowflake (rôle IAM, sans clé permanente)
- Automatiser `dbt build` avec **GitHub Actions**
- Ajouter un environnement de **production** distinct de l'environnement de développement
- Connecter un outil de BI (Power BI, Tableau) aux marts
- Documenter les colonnes des modèles intermediate

---

## Source des données

- [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle)