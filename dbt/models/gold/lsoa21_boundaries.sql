SELECT
  LSOA21CD AS lsoa_code,
  LSOA21NM AS lsoa_name,
  ST_TRANSFORM(
    SHAPE, 'EPSG:27700', 'EPSG:4326', always_xy := true
  ) AS geometry,
  '{{ invocation_id }}' :: VARCHAR
    AS _airdna_gold_run_id,
  '{{ run_started_at.isoformat() }}' :: TIMESTAMPTZ
    AS _airdna_gold_built_at
FROM ST_READ({{ source('reference', 'lsoa_boundaries') }})
