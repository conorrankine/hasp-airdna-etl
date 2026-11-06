SELECT
  property_id,
  DATE_TRUNC('month', review_date) :: DATE AS reporting_month,
  COUNT(*) AS review_count,
  COUNT(*) FILTER (WHERE review_rating = 5) AS review_count_5_star,
  COUNT(*) FILTER (WHERE review_rating = 4) AS review_count_4_star,
  COUNT(*) FILTER (WHERE review_rating = 3) AS review_count_3_star,
  COUNT(*) FILTER (WHERE review_rating = 2) AS review_count_2_star,
  COUNT(*) FILTER (WHERE review_rating = 1) AS review_count_1_star,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_gold_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_gold_built_at
FROM {{ ref('latest_reviews') }}
GROUP BY property_id, reporting_month
