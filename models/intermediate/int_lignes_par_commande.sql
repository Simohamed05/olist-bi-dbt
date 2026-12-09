-- Agrégation des lignes par commande et choix du vendeur principal (plus gros montant).
with par_vendeur as (
    select commande_id, vendeur_id, sum(prix) as montant_vendeur
    from {{ ref('stg_olist__lignes_commande') }}
    group by commande_id, vendeur_id
),

vendeur_principal as (
    select
        commande_id,
        arg_max(vendeur_id, montant_vendeur)    as vendeur_principal_id,
        count(*)                                as nb_vendeurs
    from par_vendeur
    group by commande_id
)

select
    l.commande_id,
    count(*)                    as nb_articles,
    sum(l.prix)                 as montant_produits,
    sum(l.frais_port)           as montant_frais_port,
    any_value(v.vendeur_principal_id) as vendeur_principal_id,
    any_value(v.nb_vendeurs)    as nb_vendeurs
from {{ ref('stg_olist__lignes_commande') }} l
join vendeur_principal v using (commande_id)
group by l.commande_id
