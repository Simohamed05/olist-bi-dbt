-- Géolocalisation brute : plusieurs lignes par préfixe postal (agrégées dans la couche intermediate).
select
    lpad(geolocation_zip_code_prefix, 5, '0')           as code_postal_prefixe,
    cast(geolocation_lat as double)                     as latitude,
    cast(geolocation_lng as double)                     as longitude,
    lower(strip_accents(trim(geolocation_city)))        as ville,
    upper(trim(geolocation_state))                      as etat
from {{ source('olist', 'geolocation') }}
