-- Règles métier au grain commande : client réel, montants, paiement, avis, délais et retard.
with commandes as (
    select * from {{ ref('stg_olist__commandes') }}
),
clients as (
    select client_commande_id, client_unique_id from {{ ref('stg_olist__clients') }}
)

select
    o.commande_id,
    o.statut_commande,
    o.est_annulee,
    c.client_unique_id,
    o.achat_le,
    o.livree_le,
    o.livraison_estimee_le,
    l.vendeur_principal_id,
    p.type_paiement_principal,
    coalesce(l.nb_articles, 0)                  as nb_articles,
    coalesce(l.montant_produits, 0)             as montant_produits,
    coalesce(l.montant_frais_port, 0)           as montant_frais_port,
    coalesce(p.montant_paye, 0)                 as montant_paye,
    p.nb_echeances,
    -- délais : uniquement pour les commandes réellement livrées avec une date de livraison
    (o.statut_commande = 'delivered' and o.livree_le is not null)            as est_livree,
    case when o.statut_commande = 'delivered' and o.livree_le is not null
         then round(date_diff('minute', o.achat_le, o.livree_le) / 1440.0, 2) end      as delai_livraison_jours,
    case when o.statut_commande = 'delivered' and o.livree_le is not null
         then date_diff('day', o.livraison_estimee_le::date, o.livree_le::date) end    as retard_jours,
    case when o.statut_commande = 'delivered' and o.livree_le is not null
         then o.livree_le::date > o.livraison_estimee_le::date end                     as est_en_retard,
    a.note                                      as note_avis,
    a.a_commentaire
from commandes o
join clients c using (client_commande_id)
left join {{ ref('int_lignes_par_commande') }} l using (commande_id)
left join {{ ref('int_paiements_par_commande') }} p using (commande_id)
left join {{ ref('int_avis_par_commande') }} a using (commande_id)
