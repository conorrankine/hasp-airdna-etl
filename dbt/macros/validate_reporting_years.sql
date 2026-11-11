{% macro validate_reporting_years() -%}
    {%- set start = var('reporting_start_year', 2015) -%}
    {%- set end = var('reporting_end_year', run_started_at.year - 1) -%}
    {%- if start is not integer or end is not integer
        or not 1 <= start <= end <= 9998 -%}
        {{ exceptions.raise_compiler_error(
            'reporting years must be integers satisfying '
            ~ '1 <= reporting_start_year <= reporting_end_year <= 9998'
        ) }}
    {%- endif -%}
    {{ return({'start': start, 'end': end}) }}
{%- endmacro %}
