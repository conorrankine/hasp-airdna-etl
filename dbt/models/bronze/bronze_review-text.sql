{%- set delivery_month = var('delivery_month', none) -%}
{{ config(alias = 'review_text') }}

SELECT
  * EXCLUDE (filename),
  PARSE_FILENAME(filename)
    AS _airdna_source_file,
  '{{ delivery_month }}' :: VARCHAR
    AS _airdna_drop_month,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_bronze_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_bronze_ingested_at
FROM {{ load_landing_csv(source('landing', 'review-text')) }}
