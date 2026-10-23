{%- set delivery_month = var('delivery_month', none) -%}
{{ config(alias = 'daily') }}

SELECT
  MD5(
    {{ hash_prefix('reservation_id') }} ||
    NULLIF(TRIM("Reservation ID"), '')
  ) AS reservation_id,
  MD5(
    {{ hash_prefix('property_id') }} || NULLIF(TRIM("Property ID"), '')
  ) AS property_id,
  CAST(NULLIF(TRIM("Date"), '') AS DATE)
    AS date,
  NULLIF(TRIM("Status"), '') :: VARCHAR
    AS status,
  CAST(NULLIF(TRIM("Active Listing Night"), '') AS BOOLEAN)
    AS active_listing_night,
  CAST(NULLIF(TRIM("Booked Date"), '') AS DATE)
    AS booked_date,
  CAST(NULLIF(TRIM("Price (Native)"), '') AS DOUBLE)
    AS price,
  CAST(NULLIF(TRIM("Amortized Cleaning Fee (Native)"), '') AS DOUBLE)
    AS cleaning_fee,
  CAST(NULLIF(TRIM("Daily Revenue (Native)"), '') AS DOUBLE)
    AS revenue,
  CAST(NULLIF(TRIM("Guest Fee Percentage"), '') AS DOUBLE)
    AS guest_fee_percentage,
  CAST(NULLIF(TRIM("Host Fee Percentage Applied"), '') AS DOUBLE)
    AS host_fee_percentage,
  CAST(NULLIF(TRIM("Percent Discount Applied"), '') AS DOUBLE)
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
