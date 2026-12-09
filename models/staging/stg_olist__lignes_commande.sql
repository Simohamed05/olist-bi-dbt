-- Lignes de commande : un article d'une commande.
select
    order_id                                    as commande_id,
    cast(order_item_id as integer)              as numero_ligne,
    product_id                                  as produit_id,
    seller_id                                   as vendeur_id,
    cast(shipping_limit_date as timestamp)      as date_limite_expedition,
    cast(price as decimal(12, 2))               as prix,
    cast(freight_value as decimal(12, 2))       as frais_port
from {{ source('olist', 'order_items') }}
