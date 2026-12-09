-- Consolidation des paiements : une ligne par commande.
select
    commande_id,
    count(*)                                            as nb_paiements,
    sum(montant_paiement)                               as montant_paye,
    max(nb_echeances)                                   as nb_echeances,
    -- mode principal = celui qui porte le plus gros montant
    arg_max(type_paiement, montant_paiement)            as type_paiement_principal
from {{ ref('stg_olist__paiements') }}
group by commande_id
