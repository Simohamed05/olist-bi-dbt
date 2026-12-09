-- Commandes : typage des dates et nettoyage des dates incohérentes.
with source as (
    select * from {{ source('olist', 'orders') }}
),

typee as (
    select
        order_id                                              as commande_id,
        customer_id                                           as client_commande_id,
        order_status                                          as statut_commande,
        cast(order_purchase_timestamp as timestamp)           as achat_le,
        cast(order_approved_at as timestamp)                  as approuvee_le,
        cast(order_delivered_carrier_date as timestamp)       as remise_transporteur_brute_le,
        cast(order_delivered_customer_date as timestamp)      as livree_le,
        cast(order_estimated_delivery_date as timestamp)      as livraison_estimee_le
    from source
)

select
    commande_id,
    client_commande_id,
    statut_commande,
    achat_le,
    approuvee_le,
    -- 166 dates de remise au transporteur antérieures à l'achat : incohérentes, mises à NULL
    case when remise_transporteur_brute_le < achat_le then null
         else remise_transporteur_brute_le end              as remise_transporteur_le,
    livree_le,
    livraison_estimee_le,
    statut_commande in ('canceled', 'unavailable')          as est_annulee
from typee
