#!/usr/bin/env bash

# Build and validate gold-tier tables and a new product release, then publish
# it through products/current only after all exports and checks succeed.
# Releases are retained under products/releases for manual cleanup.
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

products_directory="${AIRDNA_DATA_ROOT%/}/products"
mkdir -p -- "$products_directory/releases"
release_directory="$(mktemp -d \
    "$products_directory/releases/$(date -u +%Y%m%dT%H%M%SZ).XXXXXX")"

mkdir -p -- \
    "$release_directory/open_lsoa_yearly_england_wales" \
    "$release_directory/safeguarded_daily" \
    "$release_directory/safeguarded_monthly" \
    "$release_directory/safeguarded_yearly" \
    "$release_directory/safeguarded_review_text"

AIRDNA_PRODUCT_ROOT="$release_directory" uv run \
    --project "$project_root" dbt build \
    --project-dir "$project_root/dbt" \
    --profiles-dir "$project_root/dbt" \
    --select path:models/products \
    --indirect-selection buildable

ln -sfn "releases/${release_directory##*/}" "$products_directory/current"
printf 'Published products: %s\n' "$products_directory/current"
