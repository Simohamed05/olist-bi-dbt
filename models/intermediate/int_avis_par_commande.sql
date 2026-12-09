-- Un seul avis par commande : on garde le plus récent (547 commandes ont plusieurs avis).
with classes as (
    select
        *,
        row_number() over (
            partition by commande_id
            order by avis_repondu_le desc, avis_cree_le desc, avis_id
        ) as rang,
        count(*) over (partition by commande_id) as nb_avis
    from {{ ref('stg_olist__avis') }}
)

select
    commande_id,
    avis_id,
    note,
    message_commentaire is not null      as a_commentaire,
    avis_cree_le,
    avis_repondu_le,
    nb_avis
from classes
where rang = 1
