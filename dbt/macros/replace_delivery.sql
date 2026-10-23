{% macro get_incremental_replace_delivery_sql(arg_dict) -%}
    DELETE FROM {{ arg_dict['target_relation'] }}
    WHERE _airdna_drop_month = '{{ var("delivery_month") }}';

    {{ get_incremental_append_sql(arg_dict) }}
{%- endmacro %}
