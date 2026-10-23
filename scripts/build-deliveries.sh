#!/usr/bin/env bash

# Build bronze-tier tables for the specified data delivery months in supplied
# order, stopping at the first failed build. Requires the environment variables
# `AIRDNA_DATA_ROOT` and `AIRDNA_DATABASE_PATH` to be set.

set -euo pipefail

if [[ $# -eq 0 ]]; then
    echo "USAGE: \`scripts/build-deliveries.sh YYYY-MM [YYYY-MM ...]\`" >&2
    exit 2
fi

: "${AIRDNA_DATA_ROOT:?\
set \`AIRDNA_DATA_ROOT\` to point to the root data directory}"
: "${AIRDNA_DATABASE_PATH:?\
set \`AIRDNA_DATABASE_PATH\` to point to the DuckDB database file}"

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p -- "$(dirname -- "$AIRDNA_DATABASE_PATH")"

for delivery_month in "$@"; do
    uv run \
        --project "$project_root" dbt run \
        --project-dir "$project_root/dbt" \
        --profiles-dir "$project_root/dbt" \
        --select path:models/bronze \
        --vars "{\"delivery_month\": \"$delivery_month\"}"
done
