-- 1 000 163 lignes pour 19 015 préfixes : une seule position par préfixe (médiane, robuste aux valeurs aberrantes).
select
    code_postal_prefixe,
    median(latitude)        as latitude,
    median(longitude)       as longitude,
    mode(etat)              as etat,
    count(*)                as nb_points
from {{ ref('stg_olist__geolocalisation') }}
group by code_postal_prefixe
