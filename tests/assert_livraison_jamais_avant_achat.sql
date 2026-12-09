-- Test métier : une commande ne peut jamais être livrée avant d'avoir été achetée.
-- Le test échoue s'il renvoie au moins une ligne.
select commande_id, achat_le, livree_le
from {{ ref('stg_olist__commandes') }}
where livree_le < achat_le
