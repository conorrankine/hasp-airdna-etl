{{ config(
    alias = 'observations',
    location = env_var(
        'AIRDNA_PRODUCT_ROOT',
        env_var('AIRDNA_DATA_ROOT').rstrip('/') ~ '/products'
    ).rstrip('/')
        ~ '/safeguarded_daily'
        ~ '/observations.parquet'
) }}

SELECT
  reservation_id,
  property_id,
  date,
  status,
  active_listing_night,
  booked_date,
  price,
  cleaning_fee,
  revenue,
  guest_fee_percentage,
  host_fee_percentage,
  percentage_discount_applied
FROM {{ ref('daily_observations') }}
