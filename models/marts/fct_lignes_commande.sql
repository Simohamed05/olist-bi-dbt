-- Table de faits au grain « un article d'une commande ».
select
    {{ dbt_utils.generate_surrogate_key(['l.commande_id', 'l.numero_ligne']) }}  as ligne_commande_key,
    l.commande_id,
    l.numero_ligne,
    {{ date_key('o.achat_le') }}                                    as date_achat_key,
    {{ dbt_utils.generate_surrogate_key(['c.client_unique_id']) }}  as client_key,
    {{ dbt_utils.generate_surrogate_key(['l.produit_id']) }}        as produit_key,
    {{ dbt_utils.generate_surrogate_key(['l.vendeur_id']) }}        as vendeur_key,
    o.statut_commande,
    o.est_annulee,
    l.prix,
    l.frais_port,
    l.prix + l.frais_port                                           as montant_ligne
from {{ ref('stg_olist__lignes_commande') }} l
join {{ ref('stg_olist__commandes') }} o using (commande_id)
join {{ ref('stg_olist__clients') }} c using (client_commande_id)
