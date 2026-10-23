{%- set delivery_month = var('delivery_month', none) -%}
{{ config(alias = 'daily') }}

SELECT
  MD5(
    {{ hash_prefix('reservation_id') }} ||
    NULLIF(TRIM(reservation_id), '')
  ) AS reservation_id,
  MD5(
    {{ hash_prefix('property_id') }} || NULLIF(TRIM(property_id), '')
  ) AS property_id,
  CAST(NULLIF(TRIM(date), '') AS DATE)
    AS date,
  NULLIF(TRIM(status), '') :: VARCHAR
    AS status,
  CAST(NULLIF(TRIM(active_listing_night), '') AS BOOLEAN)
    AS active_listing_night,
  CAST(NULLIF(TRIM(booked_date), '') AS DATE)
    AS booked_date,
  CAST(NULLIF(TRIM(price_native), '') AS DOUBLE)
    AS price,
  CAST(NULLIF(TRIM(amortized_cleaning_fee_native), '') AS DOUBLE)
    AS cleaning_fee,
  CAST(NULLIF(TRIM(daily_revenue_native), '') AS DOUBLE)
    AS revenue,
  CAST(NULLIF(TRIM(guest_fee_percentage), '') AS DOUBLE)
    AS guest_fee_percentage,
  CAST(NULLIF(TRIM(host_fee_percentage_applied), '') AS DOUBLE)
    AS host_fee_percentage,
  CAST(NULLIF(TRIM(percent_discount_applied), '') AS DOUBLE)
    AS percentage_discount_applied,
  _airdna_source_file,
  _airdna_drop_month,
  _airdna_bronze_run_id,
  _airdna_bronze_ingested_at,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_silver_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_silver_built_at
FROM {{ ref('bronze_daily') }}
WHERE _airdna_drop_month = '{{ delivery_month }}'
