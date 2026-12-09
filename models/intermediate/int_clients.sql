-- Un client = un customer_unique_id (96 096 clients pour 99 441 customer_id).
-- On garde la dernière adresse connue et la date de première commande (cohorte).
with commandes_clients as (
    select
        c.client_unique_id,
        c.code_postal_prefixe,
        c.ville,
        c.etat,
        o.commande_id,
        o.achat_le
    from {{ ref('stg_olist__clients') }} c
    join {{ ref('stg_olist__commandes') }} o using (client_commande_id)
)

select
    client_unique_id,
    arg_max(code_postal_prefixe, achat_le)      as code_postal_prefixe,
    arg_max(ville, achat_le)                    as ville,
    arg_max(etat, achat_le)                     as etat,
    min(achat_le)::date                         as date_premiere_commande,
    count(distinct commande_id)                 as nb_commandes
from commandes_clients
group by client_unique_id
