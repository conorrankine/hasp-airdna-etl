{{ config(
    alias = 'reviews',
    location = env_var(
        'AIRDNA_PRODUCT_ROOT',
        env_var('AIRDNA_DATA_ROOT').rstrip('/') ~ '/products'
    ).rstrip('/')
        ~ '/safeguarded_yearly'
        ~ '/reviews.parquet'
) }}

SELECT
  property_id,
  reporting_year,
  review_count,
  review_count_5_star,
  review_count_4_star,
  review_count_3_star,
  review_count_2_star,
  review_count_1_star
FROM {{ ref('yearly_reviews') }}
