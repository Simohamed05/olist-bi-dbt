{#- Transforme une date/timestamp en clé entière AAAAMMJJ ; -1 (membre inconnu) si la date est nulle. -#}
{% macro date_key(col) -%}
    coalesce(cast(strftime(cast({{ col }} as date), '%Y%m%d') as integer), -1)
{%- endmacro %}
