{{ config(
    alias = 'observations',
    location = env_var(
        'AIRDNA_PRODUCT_ROOT',
        env_var('AIRDNA_DATA_ROOT').rstrip('/') ~ '/products'
    ).rstrip('/')
        ~ '/safeguarded_monthly'
        ~ '/observations.parquet'
) }}

SELECT
  property_id,
  reporting_month,
  revenue,
  average_daily_revenue,
  cleaning_fee,
  occupancy_rate,
  active_listing_nights,
  number_of_bookings,
  count_reservation_days,
  count_available_days,
  count_blocked_days
FROM {{ ref('monthly_observations') }}
