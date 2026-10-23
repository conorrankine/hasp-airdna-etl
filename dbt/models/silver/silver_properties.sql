{%- set delivery_month = var('delivery_month', none) -%}
{{ config(alias = 'properties') }}

SELECT
  MD5(
    {{ hash_prefix('property_id') }} || NULLIF(TRIM("Property ID"), '')
  ) AS property_id,
  MD5(
    {{ hash_prefix('host_id') }} || COALESCE(
      'abnb_' || NULLIF(TRIM("Airbnb Host ID"), ''),
      'vrbo_' || NULLIF(TRIM("VRBO Host ID"), '')
    )
  ) AS host_id,
  CAST(NULLIF(TRIM("Created Date"), '') AS DATE)
    AS created_date,
  CAST(NULLIF(TRIM("Last Scraped Date"), '') AS DATE)
    AS last_scraped_date,
  CAST(NULLIF(TRIM("Last Calendar Update"), '') AS DATE)
    AS last_calendar_update,
  NULLIF(TRIM("Listing Title"), '') :: VARCHAR
    AS listing_title,
  NULLIF(TRIM("Listing Type"), '') :: VARCHAR
    AS listing_type,
  NULLIF(TRIM("Property Type"), '') :: VARCHAR
    AS property_type,
  NULLIF(TRIM("Real Estate Property Type"), '') :: VARCHAR
    AS real_estate_property_type,
  NULLIF(TRIM("Host Type"), '') :: VARCHAR
    AS host_type,
  NULLIF(TRIM("Country"), '') :: VARCHAR
    AS country,
  NULLIF(TRIM("State"), '') :: VARCHAR
    AS state,
  NULLIF(TRIM("City"), '') :: VARCHAR
    AS city,
  NULLIF(TRIM("Postal Code"), '') :: VARCHAR
    AS postcode,
  NULLIF(TRIM("Neighborhood"), '') :: VARCHAR
    AS neighborhood,
  CAST(NULLIF(TRIM("Latitude"), '') AS DOUBLE)
    AS latitude,
  CAST(NULLIF(TRIM("Longitude"), '') AS DOUBLE)
    AS longitude,
  CAST(NULLIF(TRIM("Exact Location"), '') AS BOOLEAN)
    AS exact_location,
  NULLIF(TRIM("Location Type"), '') :: VARCHAR
    AS location_type,
  NULLIF(TRIM("Price Tier"), '') :: VARCHAR
    AS price_tier,
  CAST(NULLIF(TRIM("Bedrooms"), '') AS INTEGER)
    AS bedrooms,
  CAST(NULLIF(TRIM("Bathrooms"), '') AS DOUBLE)
    AS bathrooms,
  CAST(NULLIF(TRIM("Max Guests"), '') AS INTEGER)
    AS max_guests,
  CAST(NULLIF(TRIM("Minimum Stay"), '') AS INTEGER)
    AS min_stay,
  NULLIF(TRIM("Cancellation Policy"), '') :: VARCHAR
    AS cancellation_policy,
  CAST(NULLIF(TRIM("Response Rate"), '') AS INTEGER)
    AS response_rate,
  NULLIF(TRIM("Check in"), '') :: VARCHAR
    AS check_in,
  NULLIF(TRIM("Check out"), '') :: VARCHAR
    AS check_out,
  NULLIF(TRIM("Price Variability"), '') :: VARCHAR
    AS price_variability,
  CAST(NULLIF(TRIM("Weekly Discount"), '') AS DOUBLE)
    AS weekly_discount_pct,
  CAST(NULLIF(TRIM("Monthly Discount"), '') AS DOUBLE)
    AS monthly_discount_pct,
  CAST(NULLIF(TRIM("Host Fee PCT"), '') AS DOUBLE)
    AS host_fee_pct,
  CAST(NULLIF(TRIM("Revenue LTM (Native)"), '') AS DOUBLE)
    AS revenue_ltm,
  CAST(NULLIF(TRIM("Revenue Potential LTM (Native)"), '') AS DOUBLE)
    AS revenue_potential_ltm,
  CAST(NULLIF(TRIM("ADR (Native)"), '') AS DOUBLE)
    AS average_daily_revenue_ltm,
  CAST(NULLIF(TRIM("Occupancy Rate LTM"), '') AS DOUBLE)
    AS occupancy_rate_ltm,
  CAST(NULLIF(TRIM("Active Listing Nights LTM"), '') AS INTEGER)
    AS active_listing_nights_ltm,
  CAST(NULLIF(TRIM("Number of Bookings LTM"), '') AS INTEGER)
    AS number_of_bookings_ltm,
  CAST(NULLIF(TRIM("Number of Reviews"), '') AS INTEGER)
    AS number_of_reviews,
  CAST(NULLIF(TRIM("Count Reservation Days LTM"), '') AS INTEGER)
    AS count_reservation_days_ltm,
  CAST(NULLIF(TRIM("Count Available Days LTM"), '') AS INTEGER)
    AS count_available_days_ltm,
  CAST(NULLIF(TRIM("Count Blocked Days LTM"), '') AS INTEGER)
    AS count_blocked_days_ltm,
  CAST(NULLIF(TRIM("Number of Photos"), '') AS INTEGER)
    AS number_of_photos,
  CAST(NULLIF(TRIM("Instantbook"), '') AS BOOLEAN)
    AS instantbook,
  CAST(NULLIF(TRIM("Airbnb Superhost"), '') AS BOOLEAN)
    AS superhost,
  CAST(NULLIF(TRIM("Overall Rating"), '') AS INTEGER)
    AS overall_rating,
  CAST(NULLIF(TRIM("Communication Rating"), '') AS INTEGER)
    AS communication_rating,
  CAST(NULLIF(TRIM("Accuracy Rating"), '') AS INTEGER)
    AS accuracy_rating,
  CAST(NULLIF(TRIM("Cleanliness Rating"), '') AS INTEGER)
    AS cleanliness_rating,
  CAST(NULLIF(TRIM("Checkin Rating"), '') AS INTEGER)
    AS check_in_rating,
  CAST(NULLIF(TRIM("Location Rating"), '') AS INTEGER)
    AS location_rating,
  CAST(NULLIF(TRIM("Value Rating"), '') AS INTEGER)
    AS value_rating,
  CAST(NULLIF(TRIM("Has Pool"), '') AS BOOLEAN)
    AS has_pool,
  CAST(NULLIF(TRIM("Has Hot Tub"), '') AS BOOLEAN)
    AS has_hot_tub,
  CAST(NULLIF(TRIM("Has Air Con"), '') AS BOOLEAN)
    AS has_aircon,
  CAST(NULLIF(TRIM("Has Gym"), '') AS BOOLEAN)
    AS has_gym,
  CAST(NULLIF(TRIM("Has Kitchen"), '') AS BOOLEAN)
    AS has_kitchen,
  CAST(NULLIF(TRIM("Has Parking"), '') AS BOOLEAN)
    AS has_parking,
  CAST(NULLIF(TRIM("Pets Allowed"), '') AS BOOLEAN)
    AS pets_allowed,
  NULLIF(TRIM("Amenities"), '') :: VARCHAR
    AS amenities,
  _airdna_source_file,
  _airdna_drop_month,
  _airdna_bronze_run_id,
  _airdna_bronze_ingested_at,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_silver_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_silver_built_at
FROM {{ ref('bronze_properties') }}
WHERE _airdna_drop_month = '{{ delivery_month }}'
