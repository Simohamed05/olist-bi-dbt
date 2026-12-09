-- Dimension date : un jour par ligne de date_debut à date_fin, enrichie par le calendrier des événements.
-- Ligne -1 = membre inconnu (date de livraison absente).
with jours as (
    select cast(d as date) as date_jour
    from generate_series(cast('{{ var("date_debut") }}' as date), cast('{{ var("date_fin") }}' as date), interval 1 day) t(d)
),

evenements as (
    select
        date,
        bool_or(type_evenement = 'jour_ferie_national')                         as est_ferie,
        string_agg(libelle, ' / ') filter (where type_evenement = 'evenement_commercial') as evenement_commercial,
        string_agg(libelle, ' / ') filter (where type_evenement = 'jour_ferie_national')  as nom_jour_ferie
    from {{ ref('calendrier_evenements') }}
    group by date
),

noms as (
    select
        ['lundi','mardi','mercredi','jeudi','vendredi','samedi','dimanche'] as jours_fr,
        ['janvier','février','mars','avril','mai','juin','juillet','août','septembre','octobre','novembre','décembre'] as mois_fr
)

select
    {{ date_key('j.date_jour') }}                       as date_key,
    j.date_jour                                         as date,
    extract(day from j.date_jour)                       as jour,
    isodow(j.date_jour)                                 as numero_jour_semaine,
    n.jours_fr[isodow(j.date_jour)]                     as jour_semaine,
    isodow(j.date_jour) in (6, 7)                       as est_week_end,
    weekofyear(j.date_jour)                             as semaine,
    month(j.date_jour)                                  as mois,
    n.mois_fr[month(j.date_jour)]                       as nom_mois,
    strftime(j.date_jour, '%Y-%m')                      as annee_mois,
    quarter(j.date_jour)                                as trimestre,
    year(j.date_jour)                                   as annee,
    coalesce(e.est_ferie, false)                        as est_ferie,
    e.nom_jour_ferie,
    e.evenement_commercial
from jours j
cross join noms n
left join evenements e on e.date = j.date_jour

union all

select -1, null, null, null, 'inconnu', null, null, null, 'inconnu', 'inconnu', null, null, false, null, null
