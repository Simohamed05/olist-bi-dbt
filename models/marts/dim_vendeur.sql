-- Dimension vendeur, avec la hiérarchie ville > état > région. Ligne -1 = vendeur inconnu
-- (commandes sans aucune ligne d'article).
select
    {{ dbt_utils.generate_surrogate_key(['v.vendeur_id']) }}    as vendeur_key,
    v.vendeur_id,
    v.code_postal_prefixe,
    v.ville,
    v.etat,
    r.nom_etat,
    r.region,
    g.latitude,
    g.longitude
from {{ ref('stg_olist__vendeurs') }} v
left join {{ ref('regions_bresil') }} r on r.uf = v.etat
left join {{ ref('int_geolocalisation_par_prefixe') }} g using (code_postal_prefixe)

union all

select '-1', 'inconnu', null, 'inconnu', null, null, 'inconnu', null, null
