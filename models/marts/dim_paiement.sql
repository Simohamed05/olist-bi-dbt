-- Dimension mode de paiement (mode principal de la commande). Ligne -1 = commande sans paiement.
with types as (
    select distinct type_paiement from {{ ref('stg_olist__paiements') }}
)

select
    {{ dbt_utils.generate_surrogate_key(['type_paiement']) }}   as paiement_key,
    type_paiement,
    case type_paiement
        when 'credit_card' then 'Carte de crédit'
        when 'boleto'      then 'Boleto (bordereau bancaire)'
        when 'voucher'     then 'Bon d''achat'
        when 'debit_card'  then 'Carte de débit'
        else 'Non défini'
    end                                                         as libelle_fr
from types

union all

select '-1', 'inconnu', 'Aucun paiement enregistré'
