{% docs __overview__ %}
# Projet BI – Place de marché e-commerce Olist

Master IA 2026 – Module Business Intelligence (Pr. J. Zahir) – Hadi Mohamed, Samid Oussama.

**Problématique** : où se crée et où se perd la valeur sur la place de marché Olist ? Quelles catégories,
régions et vendeurs portent le chiffre d'affaires, et comment la performance logistique dégrade-t-elle
la satisfaction client ?

**Architecture ELT**
- **E + L** : `scripts/load_raw.py` charge les 9 CSV bruts dans le schéma `raw` de DuckDB.
- **T** : dbt transforme les données en trois couches :
  - `staging` : typage, renommage en français, nettoyage simple (une vue par fichier source) ;
  - `intermediate` : règles métier (paiements et avis consolidés par commande, vendeur principal, clients dédoublonnés, géolocalisation par préfixe) ;
  - `marts` : schéma en étoile (constellation) avec deux tables de faits (`fct_lignes_commande`, `fct_commandes`) et cinq dimensions conformes.

Le graphe de dépendances (lineage) est visible avec le bouton en bas à droite.
{% enddocs %}
