-- Dimension client au grain customer_unique_id, avec la hiérarchie ville > état > région.
select
    {{ dbt_utils.generate_surrogate_key(['c.client_unique_id']) }}  as client_key,
    c.client_unique_id,
    c.code_postal_prefixe,
    c.ville,
    c.etat,
    r.nom_etat,
    r.region,
    g.latitude,
    g.longitude,
    c.date_premiere_commande,
    strftime(c.date_premiere_commande, '%Y-%m')                     as cohorte,
    c.nb_commandes > 1                                              as est_client_recurrent
from {{ ref('int_clients') }} c
left join {{ ref('regions_bresil') }} r on r.uf = c.etat
left join {{ ref('int_geolocalisation_par_prefixe') }} g using (code_postal_prefixe)
