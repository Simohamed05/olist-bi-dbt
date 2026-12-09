-- Avis clients : typage ; la déduplication (un avis par commande) est faite dans la couche intermediate.
select
    review_id                                       as avis_id,
    order_id                                        as commande_id,
    cast(review_score as integer)                   as note,
    nullif(trim(review_comment_title), '')          as titre_commentaire,
    nullif(trim(review_comment_message), '')        as message_commentaire,
    cast(review_creation_date as timestamp)         as avis_cree_le,
    cast(review_answer_timestamp as timestamp)      as avis_repondu_le
from {{ source('olist', 'order_reviews') }}
