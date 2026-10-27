SELECT *
FROM {{ ref('silver_properties') }}
QUALIFY ROW_NUMBER() OVER (
  PARTITION BY property_id
  ORDER BY _airdna_drop_month DESC, _airdna_silver_built_at DESC
) = 1
