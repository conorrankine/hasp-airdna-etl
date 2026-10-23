{%- set delivery_month = var('delivery_month', none) -%}
{{ config(alias = 'monthly') }}

SELECT
  MD5(
    {{ hash_prefix('property_id') }} || NULLIF(TRIM("Property ID"), '')
  ) AS property_id,
  CAST(NULLIF(TRIM("Reporting Month"), '') AS DATE)
    AS reporting_month,
  CAST(NULLIF(TRIM("Active"), '') AS BOOLEAN)
    AS active,
  CAST(NULLIF(TRIM("Revenue (Native)"), '') AS DOUBLE)
    AS revenue,
  CAST(NULLIF(TRIM("Revenue Potential (Native)"), '') AS DOUBLE)
    AS revenue_potential,
  CAST(NULLIF(TRIM("ADR (Native)"), '') AS DOUBLE)
    AS average_daily_revenue,
  CAST(NULLIF(TRIM("Cleaning Fee Total (Native)"), '') AS DOUBLE)
    AS cleaning_fee,
  CAST(NULLIF(TRIM("Occupancy Rate"), '') AS DOUBLE)
    AS occupancy_rate,
  CAST(NULLIF(TRIM("Active Listing Nights"), '') AS INTEGER)
    AS active_listing_nights,
  CAST(NULLIF(TRIM("Number of Reservations"), '') AS INTEGER)
    AS number_of_bookings,
  CAST(NULLIF(TRIM("Reservation Days"), '') AS INTEGER)
    AS count_reservation_days,
  CAST(NULLIF(TRIM("Available Days"), '') AS INTEGER)
    AS count_available_days,
  CAST(NULLIF(TRIM("Blocked Days"), '') AS INTEGER)
    AS count_blocked_days,
  _airdna_source_file,
  _airdna_drop_month,
  _airdna_bronze_run_id,
  _airdna_bronze_ingested_at,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_silver_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_silver_built_at
FROM {{ ref('bronze_monthly') }}
WHERE _airdna_drop_month = '{{ delivery_month }}'
