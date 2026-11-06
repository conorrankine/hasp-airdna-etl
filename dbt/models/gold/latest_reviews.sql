SELECT
  *,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_gold_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_gold_built_at
FROM {{ ref('silver_review-text') }}
QUALIFY
  ROW_NUMBER() OVER (
    PARTITION BY property_id, review_id
    ORDER BY _airdna_drop_month DESC, _airdna_silver_built_at DESC
  ) = 1
