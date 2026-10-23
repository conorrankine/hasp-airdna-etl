{% macro reject_full_refresh() -%}
    {%- if execute and flags.FULL_REFRESH -%}
        {{ exceptions.raise_compiler_error(
            '`full-refresh` is not allowed for delivery builds; rebuild all '
            ~ 'deliveries into a new database instead'
        ) }}
    {%- endif -%}
{%- endmacro %}
