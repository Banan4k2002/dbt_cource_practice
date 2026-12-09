{% macro limit_data_dev(column_name, days=2) %}
{% if target.name == 'dev' %}
where 1 = 1
    {# and {{ column_name }} >= current_date - interval '{{ days }} days' #}
    and {{ column_name }} >= {{ dbt.dateadd(datepart='day', interval=-days, from_date_or_timestamp='current_date') }}
{% endif %}
{% endmacro %}
