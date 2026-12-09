{% macro limit_data_dev(column_name, days=2) %}
{% if target.name == 'dev' %}
where 1 = 1
    and {{ column_name }} >= current_date - interval '{{ days }} days'
{% endif %}
{% endmacro %}
