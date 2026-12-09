-- Clients : customer_id est propre à chaque commande ; customer_unique_id identifie le client réel.
select
    customer_id                                         as client_commande_id,
    customer_unique_id                                  as client_unique_id,
    lpad(customer_zip_code_prefix, 5, '0')              as code_postal_prefixe,
    lower(strip_accents(trim(customer_city)))           as ville,
    upper(trim(customer_state))                         as etat
from {{ source('olist', 'customers') }}
