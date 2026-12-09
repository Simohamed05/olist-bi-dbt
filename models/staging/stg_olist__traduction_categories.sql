-- Traduction des catégories : fichier Olist complété par le seed des 2 catégories manquantes.
select product_category_name as categorie_pt, product_category_name_english as categorie_en
from {{ source('olist', 'product_category_name_translation') }}

union all

select product_category_name, product_category_name_english
from {{ ref('traduction_categories_complement') }}
