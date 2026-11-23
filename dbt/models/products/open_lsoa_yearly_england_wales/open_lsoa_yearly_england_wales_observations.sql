{{ config(
    alias = 'observations',
    location = env_var(
        'AIRDNA_PRODUCT_ROOT',
        env_var('AIRDNA_DATA_ROOT').rstrip('/') ~ '/products'
    ).rstrip('/')
        ~ '/open_lsoa_yearly_england_wales'
        ~ '/observations.parquet'
) }}

SELECT
  lsoa_code,
  lsoa_name,
  reporting_year,
  active_listing_count,
  stay_count,
  median_revenue,
  uq_revenue,
  lq_revenue,
  median_occupancy_rate,
  uq_occupancy_rate,
  lq_occupancy_rate,
  median_overall_rating,
  uq_overall_rating,
  lq_overall_rating,
  median_review_count,
  uq_review_count,
  lq_review_count,
  proportion_entire_home,
  proportion_hotel_room,
  proportion_private_room,
  proportion_shared_room,
  proportion_budget,
  proportion_economy,
  proportion_midscale,
  proportion_upscale,
  proportion_luxury,
  proportion_host_single,
  proportion_host_small,
  proportion_host_medium,
  proportion_host_large
FROM {{ ref('open_lsoa_yearly_england_wales') }}
