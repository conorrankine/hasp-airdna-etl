{% macro load_landing_csv(location) -%}
    read_csv(
        {{ location }},
        header = true,
        all_varchar = true,
        normalize_names = true,
        delim = ',',
        quote = '"',
        escape = '"',
        hive_partitioning = false,
        filename = true,
        ignore_errors = false
    )
{%- endmacro %}
