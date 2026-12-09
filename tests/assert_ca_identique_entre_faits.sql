-- Test métier : le CA (somme des prix) doit être identique dans les deux tables de faits,
-- ce qui garantit que l'agrégation au grain commande ne perd ni ne duplique de ligne.
with lignes as (select sum(prix) as ca from {{ ref('fct_lignes_commande') }}),
     commandes as (select sum(montant_produits) as ca from {{ ref('fct_commandes') }})
select lignes.ca as ca_lignes, commandes.ca as ca_commandes
from lignes, commandes
where abs(lignes.ca - commandes.ca) > 0.01
