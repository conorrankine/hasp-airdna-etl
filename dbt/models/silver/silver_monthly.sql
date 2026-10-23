{%- set delivery_month = var('delivery_month', none) -%}
{{ config(alias = 'monthly') }}

SELECT
  MD5(
    {{ hash_prefix('property_id') }} || NULLIF(TRIM(property_id), '')
  ) AS property_id,
  CAST(NULLIF(TRIM(reporting_month), '') AS DATE)
    AS reporting_month,
  CAST(NULLIF(TRIM(active), '') AS BOOLEAN)
    AS active,
  CAST(NULLIF(TRIM(revenue_native), '') AS DOUBLE)
    AS revenue,
  CAST(NULLIF(TRIM(revenue_potential_native), '') AS DOUBLE)
    AS revenue_potential,
  CAST(NULLIF(TRIM(adr_native), '') AS DOUBLE)
    AS average_daily_revenue,
  CAST(NULLIF(TRIM(cleaning_fee_total_native), '') AS DOUBLE)
    AS cleaning_fee,
  CAST(NULLIF(TRIM(occupancy_rate), '') AS DOUBLE)
    AS occupancy_rate,
  CAST(NULLIF(TRIM(active_listing_nights), '') AS INTEGER)
    AS active_listing_nights,
  CAST(NULLIF(TRIM(number_of_reservations), '') AS INTEGER)
    AS number_of_bookings,
  CAST(NULLIF(TRIM(reservation_days), '') AS INTEGER)
    AS count_reservation_days,
  CAST(NULLIF(TRIM(available_days), '') AS INTEGER)
    AS count_available_days,
  CAST(NULLIF(TRIM(blocked_days), '') AS INTEGER)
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
