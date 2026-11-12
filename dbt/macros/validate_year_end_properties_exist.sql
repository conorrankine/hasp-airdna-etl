{% macro validate_year_end_properties_exist() -%}
    {%- set reporting_years = validate_reporting_years() -%}
    {%- set month = '%04d-01' | format(reporting_years.end + 1) -%}
    SELECT CASE WHEN EXISTS (
        SELECT 1
        FROM {{ ref('silver_properties') }}
        WHERE _airdna_drop_month = '{{ month }}'
    ) THEN TRUE ELSE ERROR(
        'Open aggregation requires the January property delivery '
        || '(drop_month={{ month }}), but no matching silver rows were found.'
    ) END
{%- endmacro %}
