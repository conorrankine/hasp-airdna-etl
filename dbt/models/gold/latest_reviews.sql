SELECT *
FROM {{ ref('silver_review-text') }}
QUALIFY
  ROW_NUMBER() OVER (
    PARTITION BY property_id, review_id
    ORDER BY _airdna_drop_month DESC, _airdna_silver_built_at DESC
  ) = 1
