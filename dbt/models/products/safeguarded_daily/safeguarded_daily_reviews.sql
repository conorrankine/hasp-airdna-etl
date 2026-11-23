{{ config(
    alias = 'reviews',
    location = env_var(
        'AIRDNA_PRODUCT_ROOT',
        env_var('AIRDNA_DATA_ROOT').rstrip('/') ~ '/products'
    ).rstrip('/')
        ~ '/safeguarded_daily'
        ~ '/reviews.parquet'
) }}

SELECT
  review_id,
  property_id,
  guest_id,
  review_date,
  review_rating,
  guest_member_since,
  guest_city,
  guest_state,
  guest_country
FROM {{ ref('latest_reviews') }}
