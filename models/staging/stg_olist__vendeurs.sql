-- Vendeurs : normalisation de la ville (minuscules, sans accents) et de l'état.
select
    seller_id                                           as vendeur_id,
    lpad(seller_zip_code_prefix, 5, '0')                as code_postal_prefixe,
    lower(strip_accents(trim(seller_city)))             as ville,
    upper(trim(seller_state))                           as etat
from {{ source('olist', 'sellers') }}
