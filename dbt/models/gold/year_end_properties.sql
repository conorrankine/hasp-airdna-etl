{{ config(materialized = 'ephemeral') }}
{%- set reporting_years = validate_reporting_years() -%}

SELECT *
FROM {{ ref('silver_properties') }}
WHERE _airdna_drop_month = '{{ '%04d-01' | format(reporting_years.end + 1) }}'
