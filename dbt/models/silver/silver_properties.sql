{%- set delivery_month = var('delivery_month', none) -%}
{%- set bronze_properties = ref('bronze_properties') -%}
{%- set columns = (
    adapter.get_columns_in_relation(bronze_properties)
    | map(attribute = 'name')
    | map('lower')
    | list
) if execute else [] -%}
{{ config(alias = 'properties') }}

SELECT
  MD5(
    {{ hash_prefix('property_id') }} || NULLIF(TRIM(property_id), '')
  ) AS property_id,
  MD5(
    {{ hash_prefix('airbnb_host_id') }} || NULLIF(TRIM(airbnb_host_id), '')
  ) AS airbnb_host_id,
  MD5(
    {{ hash_prefix('vrbo_host_id') }} || NULLIF(TRIM(vrbo_host_id), '')
  ) AS vrbo_host_id,
  {% if 'booking_host_id' in columns %}
    MD5(
      {{ hash_prefix('booking_host_id') }} || NULLIF(TRIM(booking_host_id), '')
    ) AS booking_host_id,
  {% else %}
    NULL :: VARCHAR AS booking_host_id,
  {% endif %}
  CAST(NULLIF(TRIM(created_date), '') AS DATE)
    AS created_date,
  CAST(NULLIF(TRIM(last_scraped_date), '') AS DATE)
    AS last_scraped_date,
  CAST(NULLIF(TRIM(last_calendar_update), '') AS DATE)
    AS last_calendar_update,
  NULLIF(TRIM(listing_title), '') :: VARCHAR
    AS listing_title,
  NULLIF(TRIM(listing_type), '') :: VARCHAR
    AS listing_type,
  NULLIF(TRIM(property_type), '') :: VARCHAR
    AS property_type,
  NULLIF(TRIM(real_estate_property_type), '') :: VARCHAR
    AS real_estate_property_type,
  NULLIF(TRIM(property_manager), '') :: VARCHAR
    AS property_manager,
  NULLIF(TRIM(host_type), '') :: VARCHAR
    AS host_type,
  NULLIF(TRIM(country), '') :: VARCHAR
    AS country,
  NULLIF(TRIM(state), '') :: VARCHAR
    AS state,
  NULLIF(TRIM(city), '') :: VARCHAR
    AS city,
  NULLIF(TRIM(postal_code), '') :: VARCHAR
    AS postcode,
  NULLIF(TRIM(neighborhood), '') :: VARCHAR
    AS neighborhood,
  CAST(NULLIF(TRIM(latitude), '') AS DOUBLE)
    AS latitude,
  CAST(NULLIF(TRIM(longitude), '') AS DOUBLE)
    AS longitude,
  CAST(NULLIF(TRIM(exact_location), '') AS BOOLEAN)
    AS exact_location,
  NULLIF(TRIM(price_tier), '') :: VARCHAR
    AS price_tier,
  CAST(NULLIF(TRIM(bedrooms), '') AS INTEGER)
    AS bedrooms,
  CAST(NULLIF(TRIM(bathrooms), '') AS DOUBLE)
    AS bathrooms,
  CAST(NULLIF(TRIM(max_guests), '') AS INTEGER)
    AS max_guests,
  CAST(NULLIF(TRIM(minimum_stay), '') AS INTEGER)
    AS min_stay,
  NULLIF(TRIM(cancellation_policy), '') :: VARCHAR
    AS cancellation_policy,
  CAST(NULLIF(TRIM(response_rate), '') AS INTEGER)
    AS response_rate,
  NULLIF(TRIM(check_in), '') :: VARCHAR
    AS check_in,
  NULLIF(TRIM(check_out), '') :: VARCHAR
    AS check_out,
  NULLIF(TRIM(price_variability), '') :: VARCHAR
    AS price_variability,
  CAST(NULLIF(TRIM(weekly_discount), '') AS DOUBLE)
    AS weekly_discount_pct,
  CAST(NULLIF(TRIM(monthly_discount), '') AS DOUBLE)
    AS monthly_discount_pct,
  CAST(NULLIF(TRIM(host_fee_pct), '') AS DOUBLE)
    AS host_fee_pct,
  CAST(NULLIF(TRIM(revenue_ltm_native), '') AS DOUBLE)
    AS revenue_ltm,
  CAST(NULLIF(TRIM(revenue_potential_ltm_native), '') AS DOUBLE)
    AS revenue_potential_ltm,
  CAST(NULLIF(TRIM(adr_native), '') AS DOUBLE)
    AS average_daily_revenue_ltm,
  CAST(NULLIF(TRIM(occupancy_rate_ltm), '') AS DOUBLE)
    AS occupancy_rate_ltm,
  CAST(NULLIF(TRIM(active_listing_nights_ltm), '') AS INTEGER)
    AS active_listing_nights_ltm,
  CAST(NULLIF(TRIM(number_of_bookings_ltm), '') AS INTEGER)
    AS number_of_bookings_ltm,
  CAST(NULLIF(TRIM(number_of_reviews), '') AS INTEGER)
    AS number_of_reviews,
  CAST(NULLIF(TRIM(count_reservation_days_ltm), '') AS INTEGER)
    AS count_reservation_days_ltm,
  CAST(NULLIF(TRIM(count_available_days_ltm), '') AS INTEGER)
    AS count_available_days_ltm,
  CAST(NULLIF(TRIM(count_blocked_days_ltm), '') AS INTEGER)
    AS count_blocked_days_ltm,
  CAST(NULLIF(TRIM(number_of_photos), '') AS INTEGER)
    AS number_of_photos,
  CAST(NULLIF(TRIM(instantbook), '') AS BOOLEAN)
    AS instantbook,
  CAST(NULLIF(TRIM(airbnb_superhost), '') AS BOOLEAN)
    AS superhost,
  CAST(NULLIF(TRIM(overall_rating), '') AS INTEGER)
    AS overall_rating,
  CAST(NULLIF(TRIM(communication_rating), '') AS INTEGER)
    AS communication_rating,
  CAST(NULLIF(TRIM(accuracy_rating), '') AS INTEGER)
    AS accuracy_rating,
  CAST(NULLIF(TRIM(cleanliness_rating), '') AS INTEGER)
    AS cleanliness_rating,
  CAST(NULLIF(TRIM(checkin_rating), '') AS INTEGER)
    AS check_in_rating,
  CAST(NULLIF(TRIM(location_rating), '') AS INTEGER)
    AS location_rating,
  CAST(NULLIF(TRIM(value_rating), '') AS INTEGER)
    AS value_rating,
  CAST(NULLIF(TRIM(has_pool), '') AS BOOLEAN)
    AS has_pool,
  CAST(NULLIF(TRIM(has_hot_tub), '') AS BOOLEAN)
    AS has_hot_tub,
  CAST(NULLIF(TRIM(has_air_con), '') AS BOOLEAN)
    AS has_aircon,
  CAST(NULLIF(TRIM(has_gym), '') AS BOOLEAN)
    AS has_gym,
  CAST(NULLIF(TRIM(has_kitchen), '') AS BOOLEAN)
    AS has_kitchen,
  CAST(NULLIF(TRIM(has_parking), '') AS BOOLEAN)
    AS has_parking,
  CAST(NULLIF(TRIM(pets_allowed), '') AS BOOLEAN)
    AS pets_allowed,
  NULLIF(TRIM(amenities), '') :: VARCHAR
    AS amenities,
  _airdna_source_file,
  _airdna_drop_month,
  _airdna_bronze_run_id,
  _airdna_bronze_ingested_at,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_silver_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_silver_built_at
FROM {{ bronze_properties }}
WHERE _airdna_drop_month = '{{ delivery_month }}'
