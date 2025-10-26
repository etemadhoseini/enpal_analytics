{% macro create_index_if_not_exists(relation, index_name, columns) %}
  {% set sql %}
    create index if not exists {{ index_name }}
    on {{ relation }} ({{ columns }})
  {% endset %}
  {% do run_query(sql) %}
{% endmacro %}
