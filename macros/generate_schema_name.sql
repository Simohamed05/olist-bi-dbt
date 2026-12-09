{#- Utilise directement le nom de schéma configuré (staging, intermediate, marts, seeds)
    au lieu de le préfixer par le schéma cible (main_staging...). -#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}{{ target.schema }}{%- else -%}{{ custom_schema_name | trim }}{%- endif -%}
{%- endmacro %}
