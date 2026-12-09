"""
E + L de l'ELT : charge les 9 fichiers CSV bruts Olist dans la base DuckDB (schéma raw),
sans aucune transformation. Toutes les transformations sont faites ensuite par dbt.

Usage (depuis la racine du projet) :
    python scripts/load_raw.py            # CSV attendus dans ./data
    python scripts/load_raw.py chemin/vers/data
"""
import pathlib
import sys

import duckdb

RACINE = pathlib.Path(__file__).resolve().parent.parent
DATA = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else RACINE / "data"
BASE = RACINE / "olist.duckdb"

FICHIERS = {
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "products": "olist_products_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
    "product_category_name_translation": "product_category_name_translation.csv",
}

manquants = [f for f in FICHIERS.values() if not (DATA / f).exists()]
if manquants:
    sys.exit(f"Fichiers manquants dans {DATA} : {', '.join(manquants)}")

con = duckdb.connect(str(BASE))
con.execute("CREATE SCHEMA IF NOT EXISTS raw")
for table, fichier in FICHIERS.items():
    chemin = (DATA / fichier).as_posix()
    # all_varchar : on garde les valeurs brutes en texte ; le typage est fait dans la couche staging de dbt
    con.execute(f"""
        CREATE OR REPLACE TABLE raw.{table} AS
        SELECT * FROM read_csv('{chemin}', header = true, all_varchar = true)
    """)
    n = con.execute(f"SELECT COUNT(*) FROM raw.{table}").fetchone()[0]
    print(f"raw.{table:<36} {n:>9,} lignes".replace(",", " "))
con.close()
print(f"\nBase prête : {BASE}")
