-- Table de faits au grain « une commande ».
select
    commande_id,
    {{ date_key('achat_le') }}                                      as date_achat_key,
    {{ date_key('livree_le') }}                                     as date_livraison_key,
    {{ date_key('livraison_estimee_le') }}                          as date_livraison_estimee_key,
    {{ dbt_utils.generate_surrogate_key(['client_unique_id']) }}    as client_key,
    case when vendeur_principal_id is null then '-1'
         else {{ dbt_utils.generate_surrogate_key(['vendeur_principal_id']) }} end   as vendeur_principal_key,
    case when type_paiement_principal is null then '-1'
         else {{ dbt_utils.generate_surrogate_key(['type_paiement_principal']) }} end as paiement_key,
    statut_commande,
    nb_articles,
    montant_produits,
    montant_frais_port,
    montant_paye,
    nb_echeances,
    delai_livraison_jours,
    retard_jours,
    cast(est_livree as integer)                                     as est_livree,
    cast(est_en_retard as integer)                                  as est_en_retard,
    note_avis,
    cast(a_commentaire as integer)                                  as a_commentaire,
    cast(est_annulee as integer)                                    as est_annulee
from {{ ref('int_commandes_enrichies') }}
