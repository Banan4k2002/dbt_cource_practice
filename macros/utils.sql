{%- macro concat_columns(columns, delim=', ') %}
    {%- for column in columns -%}
        {{ column }} {% if not loop.last %} || '{{ delim }}' || {% endif %}
    {%- endfor -%}
{% endmacro %}


{%- macro drop_old_relations(dryrun=False) %}

    {% if execute %}

    {# Находим все models, seeds, snapshots проекта dbt #}
    {% set current_models = [] %}

    {% for node in graph.nodes.values() | selectattr('resource_type', 'in', ['model', 'snapshot', 'seed']) %}
        {% do current_models.append(node.name) %}
    {% endfor %}

    {# {% do log(current_models, True) %} #}

    {# Формирование скрипта удаления #}

    {% set cleanup_query %}
        with MODELS_TO_DROP as (
            select
                case
                    when TABLE_TYPE = 'BASE TABLE' then 'TABLE'
                    when TABLE_TYPE = 'VIEW' then 'VIEW'
                end as RELATION_TYPE,
                concat_ws('.', TABLE_CATALOG, TABLE_SCHEMA, TABLE_NAME) as RELATION_NAME
            from {{ target.database }}.INFORMATION_SCHEMA.TABLES
            where 1 = 1
                and TABLE_SCHEMA = '{{ target.schema }}'
                and UPPER(TABLE_NAME) not in (
                    {%- for model in current_models -%}
                        '{{ model.upper() }}'
                        {%- if not loop.last -%},{%- endif %}
                    {%- endfor -%}
                )
        )
        select
            'DROP ' || RELATION_TYPE || ' IF EXISTS ' || RELATION_NAME || ' CASCADE;' as DROP_COMMANDS
        from MODELS_TO_DROP;
    {% endset %}

    {% set drop_commands = run_query(cleanup_query).columns[0].values() %}

    {# Удаление / Вывод в лог #}

    {% if drop_commands %}
        {% if dryrun | as_bool == False %}
            {% do log('Executing DROP commands ...', True) %}
        {% else %}
            {% do log('Printing DROP commands ...', True) %}
        {% endif %}

        {% for drop_command in drop_commands %}
            {% do log(drop_command, True) %}
            {% if dryrun | as_bool == False %}
                {% do run_query(drop_command) %}
            {% endif %}
        {% endfor %}

    {% else %}
        {% do log('No relations to clear', True) %}

    {% endif %}

    {% endif %}

{% endmacro %}
