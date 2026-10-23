{% macro validate_delivery_month() -%}
    {%- if execute -%}
        {%- set month = var('delivery_month', none) -%}
        {%- if month is not string or not modules.re.fullmatch(
            '(?!0000)[0-9]{4}-(0[1-9]|1[0-2])', month
        ) -%}
            {{ exceptions.raise_compiler_error(
                'expected a valid delivery month in YYYY-MM format'
            ) }}
        {%- endif -%}
    {%- endif -%}
{%- endmacro %}
