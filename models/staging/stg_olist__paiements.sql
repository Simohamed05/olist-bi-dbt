-- Paiements : une ligne par paiement (une commande peut en avoir plusieurs).
select
    order_id                                    as commande_id,
    cast(payment_sequential as integer)         as sequence_paiement,
    payment_type                                as type_paiement,
    cast(payment_installments as integer)       as nb_echeances,
    cast(payment_value as decimal(12, 2))       as montant_paiement
from {{ source('olist', 'order_payments') }}
