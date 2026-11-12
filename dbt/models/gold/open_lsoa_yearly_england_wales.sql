{{ config(pre_hook = "{{ validate_year_end_properties_exist() }}") }}
{%- set reporting_years = validate_reporting_years() -%}
{%- set reporting_start_year = reporting_years.start -%}
{%- set reporting_end_year = reporting_years.end -%}

WITH PROPERTIES AS (
  SELECT
    properties.property_id,
    properties.listing_type,
    properties.price_tier,
    properties.host_type,
    properties.overall_rating,
    ST_POINT(properties.longitude, properties.latitude) AS property_point
  FROM {{ ref('year_end_properties') }} AS properties
  WHERE properties.latitude IS NOT NULL
    AND properties.longitude IS NOT NULL
    AND properties.state IN (
      'East Midlands',
      'East of England',
      'London',
      'North East England',
      'North West England',
      'South East',
      'South West England',
      'West Midlands',
      'Yorkshire and the Humber',
      'Wales'
    )
),

YEARLY_OBSERVATIONS AS (
  SELECT
    property_id,
    YEAR(reporting_year) :: INTEGER AS reporting_year,
    active_listing_nights > 0 AS active,
    revenue,
    number_of_bookings AS stay_count,
    occupancy_rate
  FROM {{ ref('yearly_observations') }}
  WHERE YEAR(reporting_year) BETWEEN {{ reporting_start_year }}
      AND {{ reporting_end_year }}
),

YEARLY_REVIEWS AS (
  SELECT
    property_id,
    YEAR(reporting_year) :: INTEGER AS reporting_year,
    review_count
  FROM {{ ref('yearly_reviews') }}
  WHERE YEAR(reporting_year) BETWEEN {{ reporting_start_year }}
    AND {{ reporting_end_year }}
),

OPEN_PROPERTIES_YEARLY AS (
  SELECT
    yearly.property_id,
    yearly.reporting_year,
    yearly.active,
    yearly.revenue,
    yearly.stay_count,
    yearly.occupancy_rate,
    COALESCE(reviews.review_count, 0) :: INTEGER AS review_count,
    properties.listing_type,
    properties.price_tier,
    properties.host_type,
    properties.overall_rating
  FROM YEARLY_OBSERVATIONS AS yearly
  INNER JOIN PROPERTIES AS properties
    USING (property_id)
  LEFT JOIN YEARLY_REVIEWS AS reviews
    USING (property_id, reporting_year)
),

LSOAS AS (
  SELECT lsoa_code, lsoa_name, geometry
  FROM {{ ref('lsoa21_boundaries') }}
),

PROPERTY_LSOA_MATCHES AS (
  SELECT
    properties.property_id,
    lsoas.lsoa_code
  FROM PROPERTIES AS properties
  INNER JOIN LSOAS AS lsoas
    ON ST_COVERS(lsoas.geometry, properties.property_point)
  QUALIFY ROW_NUMBER() OVER (
    PARTITION BY properties.property_id
    ORDER BY lsoas.lsoa_code
  ) = 1
),

LSOA_YEAR_PANEL AS (
  SELECT
    lsoas.lsoa_code,
    lsoas.lsoa_name,
    reporting_year
  FROM LSOAS AS lsoas
  CROSS JOIN RANGE(
    {{ reporting_start_year }}, {{ reporting_end_year }} + 1
  ) AS years(reporting_year)
),

LSOA_YEARLY AS (
  SELECT
    matches.lsoa_code,
    observations.reporting_year,
    COUNT(*) FILTER (WHERE observations.active) :: INTEGER
      AS active_listing_count,
    SUM(observations.stay_count) :: INTEGER
      AS stay_count,
    QUANTILE_CONT(observations.revenue, 0.50)
      FILTER (WHERE observations.active)
      AS median_revenue,
    QUANTILE_CONT(observations.revenue, 0.75)
      FILTER (WHERE observations.active)
      AS uq_revenue,
    QUANTILE_CONT(observations.revenue, 0.25)
      FILTER (WHERE observations.active)
      AS lq_revenue,
    QUANTILE_CONT(observations.occupancy_rate, 0.50)
      FILTER (WHERE observations.active)
      AS median_occupancy_rate,
    QUANTILE_CONT(observations.occupancy_rate, 0.75)
      FILTER (WHERE observations.active)
      AS uq_occupancy_rate,
    QUANTILE_CONT(observations.occupancy_rate, 0.25)
      FILTER (WHERE observations.active)
      AS lq_occupancy_rate,
    ROUND(
      QUANTILE_CONT(observations.overall_rating, 0.50)
        FILTER (WHERE observations.active)
    ) :: INTEGER AS median_overall_rating,
    ROUND(
      QUANTILE_CONT(observations.overall_rating, 0.75)
        FILTER (WHERE observations.active)
    ) :: INTEGER AS uq_overall_rating,
    ROUND(
      QUANTILE_CONT(observations.overall_rating, 0.25)
        FILTER (WHERE observations.active)
    ) :: INTEGER AS lq_overall_rating,
    ROUND(
      QUANTILE_CONT(observations.review_count, 0.50)
        FILTER (WHERE observations.active)
    ) :: INTEGER AS median_review_count,
    ROUND(
      QUANTILE_CONT(observations.review_count, 0.75)
        FILTER (WHERE observations.active)
    ) :: INTEGER AS uq_review_count,
    ROUND(
      QUANTILE_CONT(observations.review_count, 0.25)
        FILTER (WHERE observations.active)
    ) :: INTEGER AS lq_review_count,
    AVG(
      COALESCE(
        observations.listing_type = 'Entire home/apt', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_entire_home,
    AVG(
      COALESCE(
        observations.listing_type = 'Hotel room', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_hotel_room,
    AVG(
      COALESCE(
        observations.listing_type = 'Private room', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_private_room,
    AVG(
      COALESCE(
        observations.listing_type = 'Shared room', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_shared_room,
    AVG(
      COALESCE(
        observations.price_tier = 'budget', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_budget,
    AVG(
      COALESCE(
        observations.price_tier = 'economy', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_economy,
    AVG(
      COALESCE(
        observations.price_tier = 'midscale', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_midscale,
    AVG(
      COALESCE(
        observations.price_tier = 'upscale', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_upscale,
    AVG(
      COALESCE(
        observations.price_tier = 'luxury', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_luxury,
    AVG(
      COALESCE(
        observations.host_type = '1 Unit', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_host_single,
    AVG(
      COALESCE(
        observations.host_type = '2-5 Units', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_host_small,
    AVG(
      COALESCE(
        observations.host_type = '6-20 Units', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_host_medium,
    AVG(
      COALESCE(
        observations.host_type = '21+ Units', FALSE
      ) :: INTEGER
    )
      FILTER (WHERE observations.active)
      AS proportion_host_large
  FROM OPEN_PROPERTIES_YEARLY AS observations
  INNER JOIN PROPERTY_LSOA_MATCHES AS matches
    USING (property_id)
  GROUP BY
    matches.lsoa_code,
    observations.reporting_year
),

LSOA_YEARLY_WITH_SUPPRESSION AS (
  SELECT
    panel.lsoa_code,
    panel.lsoa_name,
    panel.reporting_year,
    aggregates.* EXCLUDE (lsoa_code, reporting_year),
    COALESCE(aggregates.active_listing_count, 0) >= 10
      AND COALESCE(aggregates.stay_count, 0) >= 10
      AS publish_metrics
  FROM LSOA_YEAR_PANEL AS panel
  LEFT JOIN LSOA_YEARLY AS aggregates
    USING (lsoa_code, reporting_year)
)

SELECT
  lsoa_code,
  lsoa_name,
  reporting_year :: INTEGER
    AS reporting_year,
  COALESCE(active_listing_count, 0) :: INTEGER
    AS active_listing_count,
  COALESCE(stay_count, 0) :: INTEGER
    AS stay_count,
  CASE WHEN publish_metrics THEN median_revenue END
    AS median_revenue,
  CASE WHEN publish_metrics THEN uq_revenue END
    AS uq_revenue,
  CASE WHEN publish_metrics THEN lq_revenue END
    AS lq_revenue,
  CASE WHEN publish_metrics THEN median_occupancy_rate END
    AS median_occupancy_rate,
  CASE WHEN publish_metrics THEN uq_occupancy_rate END
    AS uq_occupancy_rate,
  CASE WHEN publish_metrics THEN lq_occupancy_rate END
    AS lq_occupancy_rate,
  CASE WHEN publish_metrics THEN median_overall_rating END
    AS median_overall_rating,
  CASE WHEN publish_metrics THEN uq_overall_rating END
    AS uq_overall_rating,
  CASE WHEN publish_metrics THEN lq_overall_rating END
    AS lq_overall_rating,
  CASE WHEN publish_metrics THEN median_review_count END
    AS median_review_count,
  CASE WHEN publish_metrics THEN uq_review_count END
    AS uq_review_count,
  CASE WHEN publish_metrics THEN lq_review_count END
    AS lq_review_count,
  CASE WHEN publish_metrics THEN proportion_entire_home END
    AS proportion_entire_home,
  CASE WHEN publish_metrics THEN proportion_hotel_room END
    AS proportion_hotel_room,
  CASE WHEN publish_metrics THEN proportion_private_room END
    AS proportion_private_room,
  CASE WHEN publish_metrics THEN proportion_shared_room END
    AS proportion_shared_room,
  CASE WHEN publish_metrics THEN proportion_budget END
    AS proportion_budget,
  CASE WHEN publish_metrics THEN proportion_economy END
    AS proportion_economy,
  CASE WHEN publish_metrics THEN proportion_midscale END
    AS proportion_midscale,
  CASE WHEN publish_metrics THEN proportion_upscale END
    AS proportion_upscale,
  CASE WHEN publish_metrics THEN proportion_luxury END
    AS proportion_luxury,
  CASE WHEN publish_metrics THEN proportion_host_single END
    AS proportion_host_single,
  CASE WHEN publish_metrics THEN proportion_host_small END
    AS proportion_host_small,
  CASE WHEN publish_metrics THEN proportion_host_medium END
    AS proportion_host_medium,
  CASE WHEN publish_metrics THEN proportion_host_large END
    AS proportion_host_large,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_gold_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_gold_built_at
FROM LSOA_YEARLY_WITH_SUPPRESSION
ORDER BY
  lsoa_code,
  reporting_year
