-- macros/schema_naming.sql
{% macro generate_schema_name(custom_schema_name, node) -%}
  {# Use the configured +schema literally (no project prefix). 
     If none is set, fall back to the target.schema. #}
  {%- if custom_schema_name is not none and custom_schema_name | trim != '' -%}
    {{ custom_schema_name | trim }}
  {%- else -%}
    {{ target.schema }}
  {%- endif -%}
{%- endmacro %}
