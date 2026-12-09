-- Produits : correction des noms de colonnes mal orthographiés (lenght) et catégorie manquante.
select
    product_id                                                  as produit_id,
    coalesce(nullif(trim(product_category_name), ''), 'non_renseignee') as categorie_pt,
    cast(product_name_lenght as integer)                        as longueur_nom,
    cast(product_description_lenght as integer)                 as longueur_description,
    cast(product_photos_qty as integer)                         as nb_photos,
    cast(product_weight_g as integer)                           as poids_g,
    cast(product_length_cm as integer)                          as longueur_cm,
    cast(product_height_cm as integer)                          as hauteur_cm,
    cast(product_width_cm as integer)                           as largeur_cm
from {{ source('olist', 'products') }}
