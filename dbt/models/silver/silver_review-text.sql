{%- set delivery_month = var('delivery_month', none) -%}
{{ config(alias = 'review_text') }}

SELECT
  MD5(
    {{ hash_prefix('review_id') }} || NULLIF(TRIM("review_id"), '')
  ) AS review_id,
  MD5(
    {{ hash_prefix('property_id') }} ||
    'abnb_' || NULLIF(TRIM("airbnb_property_id"), '')
  ) AS property_id,
  MD5(
    {{ hash_prefix('guest_id') }} || NULLIF(TRIM("guest_id"), '')
  ) AS guest_id,
  CAST(NULLIF(TRIM("review_date"), '') AS DATE)
    AS review_date,
  NULLIF(CAST(NULLIF(TRIM("review_rating"), '') AS INTEGER), 0)
    AS review_rating,
  NULLIF(TRIM("review_highlight"), '') :: VARCHAR
    AS review_highlight,
  NULLIF(TRIM("review_original_text"), '') :: VARCHAR
    AS review_text,
  NULLIF(TRIM("review_language_code"), '') :: VARCHAR
    AS review_language_code,
  NULLIF(TRIM("review_translated_text"), '') :: VARCHAR
    AS review_text_translated,
  CAST(NULLIF(TRIM("guest_member_since"), '') AS DATE)
    AS guest_member_since,
  NULLIF(TRIM("guest_city"), '') :: VARCHAR
    AS guest_city,
  NULLIF(TRIM("guest_state"), '') :: VARCHAR
    AS guest_state,
  NULLIF(TRIM("guest_country"), '') :: VARCHAR
    AS guest_country,
  _airdna_source_file,
  _airdna_drop_month,
  _airdna_bronze_run_id,
  _airdna_bronze_ingested_at,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_silver_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_silver_built_at
FROM {{ ref('bronze_review-text') }}
WHERE _airdna_drop_month = '{{ delivery_month }}'
