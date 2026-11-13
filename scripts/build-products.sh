#!/usr/bin/env bash

# Build and validate gold-tier tables, then export and validate all
# data products, stopping at the first failed build.
# Requires `AIRDNA_DATA_ROOT` and `AIRDNA_DATABASE_PATH`.

set -euo pipefail

if [[ $# -ne 0 ]]; then
    echo 'USAGE: scripts/build-products.sh' >&2
    exit 2
fi

: "${AIRDNA_DATA_ROOT:?\
set \`AIRDNA_DATA_ROOT\` to point to the root data directory}"
: "${AIRDNA_DATABASE_PATH:?\
set \`AIRDNA_DATABASE_PATH\` to point to the DuckDB database file}"

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

uv run \
    --project "$project_root" dbt build \
    --project-dir "$project_root/dbt" \
    --profiles-dir "$project_root/dbt" \
    --select path:models/gold \
    --indirect-selection buildable

mkdir -p -- \
    "$AIRDNA_DATA_ROOT/products/open_lsoa_yearly_england_wales" \
    "$AIRDNA_DATA_ROOT/products/safeguarded_daily" \
    "$AIRDNA_DATA_ROOT/products/safeguarded_monthly" \
    "$AIRDNA_DATA_ROOT/products/safeguarded_yearly" \
    "$AIRDNA_DATA_ROOT/products/safeguarded_review_text"

uv run \
    --project "$project_root" dbt build \
    --project-dir "$project_root/dbt" \
    --profiles-dir "$project_root/dbt" \
    --select path:models/products \
    --indirect-selection buildable
