SELECT
  property_id,
  DATE_TRUNC('month', date) :: DATE AS reporting_month,
  COALESCE(SUM(revenue), 0) AS revenue,
  COALESCE(AVG(revenue), 0) AS average_daily_revenue,
  COALESCE(SUM(cleaning_fee), 0) AS cleaning_fee,
  COALESCE(
    COUNT(*) FILTER (WHERE status = 'R') :: DOUBLE /
      NULLIF(COUNT(*) FILTER (WHERE active_listing_night), 0),
    0
  )
    AS occupancy_rate,
  COUNT(*) FILTER (WHERE active_listing_night) AS active_listing_nights,
  COUNT(DISTINCT reservation_id) AS number_of_bookings,
  COUNT(*) FILTER (WHERE status = 'R') AS count_reservation_days,
  COUNT(*) FILTER (WHERE status = 'A') AS count_available_days,
  COUNT(*) FILTER (WHERE status = 'B') AS count_blocked_days,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_gold_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_gold_built_at
FROM {{ ref('daily_observations') }}
GROUP BY property_id, reporting_month
