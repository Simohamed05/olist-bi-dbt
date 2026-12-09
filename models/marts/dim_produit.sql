-- Dimension produit, avec la hiérarchie produit > catégorie.
select
    {{ dbt_utils.generate_surrogate_key(['p.produit_id']) }}    as produit_key,
    p.produit_id,
    p.categorie_pt,
    coalesce(t.categorie_en, p.categorie_pt)                    as categorie_en,
    p.poids_g,
    p.longueur_cm * p.hauteur_cm * p.largeur_cm                 as volume_cm3,
    p.nb_photos
from {{ ref('stg_olist__produits') }} p
left join {{ ref('stg_olist__traduction_categories') }} t using (categorie_pt)
