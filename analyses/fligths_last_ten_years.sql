{% set current_date = run_started_at | string | truncate(10, True, "")   %}
{% set current_year = run_started_at | string | truncate(4, True, "") | int  %}
{% set prev_year = current_year - 10 %}

SELECT
    COUNT(*) as {{ adapter.quote('cnt') }}
FROM
    {{ ref('fct_flights') }}
WHERE
    scheduled_departure BETWEEN '{{ current_date }}' AND '{{ current_date | replace(current_year, prev_year) }}'

{%-
    set source_relation = adapter.get_relation(
        database='dwh_flight',
        schema='intermediate',
        identifier='fct_flights'
    )
%}

{{ source_relation.database }}
{{ source_relation.schema }}
{{ source_relation.identifier }}
{{ source_relation.include(database=false) }}
{{ source_relation.is_table }}
{{ source_relation.is_view }}
{{ source_relation.is_cte }}


{%-
    set api_source_relation = api.Relation.create(
        database='dwh_flight',
        schema='intermediate',
        identifier='fct_bookings',
        type='table'
    )
%}

{{ api_source_relation.database }}
{{ api_source_relation.schema }}
{{ api_source_relation.identifier }}
{{ api_source_relation.include(database=false) }}
{{ api_source_relation.is_table }}
{{ api_source_relation.is_view }}
{{ api_source_relation.is_cte }}


{%-
    set loaded_source_relation = load_relation(
        ref('fct_bookings')
    )
%}

{{ loaded_source_relation.database }}
{{ loaded_source_relation.schema }}
{{ loaded_source_relation.identifier }}
{{ loaded_source_relation.include(database=false) }}
{{ loaded_source_relation.is_table }}
{{ loaded_source_relation.is_view }}
{{ loaded_source_relation.is_cte }}


{%-
    set columns = adapter.get_columns_in_relation(
        loaded_source_relation
    )
%}

{% for column in columns -%}
    {{ 'Columns: ' ~ column }}
{% endfor %}

{%
    do adapter.create_schema(
        api.Relation.create(
            database='dwh_flight',
            schema='intermediate'
        )
    )
%}

{%
    do adapter.drop_schema(
        api.Relation.create(
            database='dwh_flight',
            schema='test_schema'
        )
    )
%}

{%-
    set fct_flights = api.Relation.create(
        database='dwh_flight',
        schema='intermediate',
        identifier='fct_flights',
        type='table'
    )
-%}

{%-
    set stg_flights__flights = api.Relation.create(
        database='dwh_flight',
        schema='intermediate',
        identifier='stg_flights__flights',
        type='table'
    )
-%}

{%- for column in adapter.get_missing_columns(stg_flights__flights, fct_flights) -%}
    {{ 'Columns: ' ~ column }}
{% endfor %}

{%
    do adapter.expand_target_column_types(
        stg_flights__flights,
        fct_flights
    )
%}

{%- for column in adapter.get_columns_in_relation(stg_flights__flights) -%}
    {{ 'Columns: ' ~ column }}
{% endfor %}

{% for column in adapter.get_columns_in_relation(fct_flights) -%}
    {{ 'Columns: ' ~ column }}
{% endfor %}
