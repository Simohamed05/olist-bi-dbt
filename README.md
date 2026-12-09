# Projet BI – Piloter une place de marché e-commerce (Olist)

Projet de fin du module Business Intelligence – Master Intelligence Artificielle (M1),
Faculté des Sciences Semlalia, Université Cadi Ayyad – encadré par Pr. J. Zahir.

**Équipe :** HADI Mohamed, SAMID Oussama

Solution BI complète sur le jeu de données *Brazilian E-Commerce Public Dataset by Olist* :
chargement des données brutes dans DuckDB, transformation avec **dbt-core** en schéma en étoile,
tests de qualité, documentation, puis tableau de bord Power BI.

---

## 1. Architecture

```
CSV Kaggle ──(E+L : scripts/load_raw.py)──▶ DuckDB, schéma raw
                                              │
                         dbt (T) ─────────────┤
                                              ▼
   staging (vues)  ──▶  intermediate (vues)  ──▶  marts (tables : schéma en étoile)
                                                          │
                                  scripts/export_powerbi.py ──▶ exports/*.csv ──▶ Power BI
```

| Couche | Rôle | Modèles |
|---|---|---|
| `staging` | Typage, renommage en français, nettoyage simple (1 vue par fichier) | `stg_olist__*` (9) |
| `intermediate` | Règles métier | paiements et avis consolidés par commande, vendeur principal, clients dédoublonnés, géolocalisation par préfixe, commandes enrichies |
| `marts` | Schéma en étoile (constellation) | `fct_lignes_commande`, `fct_commandes`, `dim_date`, `dim_client`, `dim_vendeur`, `dim_produit`, `dim_paiement` |
| `seeds` | Enrichissements versionnés | `regions_bresil`, `calendrier_evenements`, `traduction_categories_complement` |

**Granularité des faits**
- `fct_lignes_commande` : un article d'une commande (order_id + order_item_id) – CA, frais de port.
- `fct_commandes` : une commande – panier, paiement, délai, retard, avis, annulation.

## 2. Reproduire le projet

Prérequis : Python 3.10 à 3.13, Git.

```bash
# 1. Cloner le dépôt
git clone https://github.com/<votre-compte>/olist-bi-dbt.git
cd olist-bi-dbt

# 2. Environnement Python
python -m venv venv
venv\Scripts\activate          # Windows   (Mac/Linux : source venv/bin/activate)
pip install -r requirements.txt

# 3. Données brutes : télécharger le dataset Kaggle et copier les 9 CSV dans data/
#    https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

# 4. Extraction + chargement (E + L) dans DuckDB (schéma raw)
python scripts/load_raw.py

# 5. Transformation (T) : paquets, seeds, modèles et tests
dbt deps
dbt debug
dbt build

# 6. Documentation et graphe de dépendances (lineage)
dbt docs generate
dbt docs serve                 # ouvre http://localhost:8080

# 7. Export des tables du schéma en étoile pour Power BI
python scripts/export_powerbi.py
```

Le profil de connexion (`profiles.yml`) est fourni dans le dépôt : dbt le lit automatiquement
quand les commandes sont lancées depuis ce dossier. La base créée est `olist.duckdb`.

## 3. Tests de qualité

- `unique` et `not_null` sur toutes les clés primaires ;
- `relationships` entre chaque clé étrangère des faits et sa dimension ;
- `accepted_values` (statuts, notes, indicateurs 0/1) et `dbt_utils.accepted_range` (prix ≥ 0, note entre 1 et 5) ;
- tests métier (`tests/`) :
  - `assert_livraison_jamais_avant_achat` : aucune livraison antérieure à l'achat ;
  - `assert_ca_identique_entre_faits` : le CA est identique dans les deux tables de faits.

## 4. Principaux choix de nettoyage

| Problème | Traitement |
|---|---|
| Commandes annulées / indisponibles (1,24 %) | Conservées avec `est_annulee = 1`, exclues du CA dans le tableau de bord |
| Dates de livraison manquantes | Délais à NULL ; clé de date = -1 (membre inconnu) |
| 166 dates de remise au transporteur antérieures à l'achat | Mises à NULL |
| Avis multiples (547 commandes) | Un avis par commande : le plus récent |
| Doublons de géolocalisation (1 M de lignes, 19 015 préfixes) | Une position médiane par préfixe |
| 610 produits sans catégorie, 2 catégories non traduites | « non_renseignee » ; seed de traduction |
| Paiements multiples (2 961 commandes) | Somme, max des échéances, mode principal |
| 99 441 customer_id pour 96 096 clients réels | `dim_client` au grain customer_unique_id |

## 5. Sources et licences

| Source | Licence | Utilisation |
|---|---|---|
| [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), récupéré le 29/10/2026 | CC BY-NC-SA 4.0 | Données principales (schéma raw) |
| Régions du Brésil – IBGE | Données publiques, réutilisation avec citation | Seed `regions_bresil.csv` (état → région) |
| Jours fériés du Brésil – bibliothèque Python [holidays](https://pypi.org/project/holidays/) | MIT | Seed `calendrier_evenements.csv`, complété par les événements commerciaux (Black Friday, fête des mères…) |
| Traduction des 2 catégories manquantes | Création de l'équipe | Seed `traduction_categories_complement.csv` |

Les données Olist sont anonymisées : aucune tentative de ré-identification n'est faite.

## 6. Structure du dépôt

```
├── dbt_project.yml        configuration du projet dbt
├── profiles.yml           connexion à DuckDB
├── packages.yml           paquet dbt_utils
├── requirements.txt       versions Python
├── scripts/               load_raw.py (E+L), export_powerbi.py
├── seeds/                 enrichissements versionnés (+ _seeds.yml)
├── models/
│   ├── staging/           sources (_sources.yml) et modèles stg_*
│   ├── intermediate/      règles métier int_*
│   └── marts/             faits et dimensions du schéma en étoile
├── macros/                date_key, generate_schema_name
├── tests/                 tests métier
└── data/                  CSV bruts (non versionnés)
```
