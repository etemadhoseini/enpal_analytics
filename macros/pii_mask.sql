{% macro pii_mask(column_name) %}
  {% if target.name != 'prod' %}
    md5({{ column_name }})
  {% else %}
    {{ column_name }}
  {% endif %}
{% endmacro %}
