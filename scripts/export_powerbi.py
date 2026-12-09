"""
Exporte les tables du schéma en étoile (schéma marts) en fichiers CSV pour Power BI.
À lancer après `dbt build`. Les fichiers sont écrits dans ./exports.

Usage : python scripts/export_powerbi.py
"""
import pathlib

import duckdb

RACINE = pathlib.Path(__file__).resolve().parent.parent
SORTIE = RACINE / "exports"
SORTIE.mkdir(exist_ok=True)

con = duckdb.connect(str(RACINE / "olist.duckdb"), read_only=True)
tables = [r[0] for r in con.execute(
    "SELECT table_name FROM information_schema.tables WHERE table_schema = 'marts' ORDER BY 1").fetchall()]
for t in tables:
    chemin = (SORTIE / f"{t}.csv").as_posix()
    con.execute(f"COPY marts.{t} TO '{chemin}' (HEADER, DELIMITER ',')")
    n = con.execute(f"SELECT COUNT(*) FROM marts.{t}").fetchone()[0]
    print(f"{t:<24} {n:>9,} lignes -> exports/{t}.csv".replace(",", " "))
con.close()
