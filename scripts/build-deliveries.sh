#!/usr/bin/env bash

# Build and validate bronze- and silver-tier tables for the specified data
# delivery months in supplied order, stopping at the first failed build.
# Incomplete deliveries remain marked beside the database until a rerun succeeds.
# Requires `AIRDNA_DATA_ROOT`, `AIRDNA_DATABASE_PATH` and `AIRDNA_HASH_SALT`.

set -euo pipefail

if [[ $# -eq 0 ]]; then
    echo "USAGE: \`scripts/build-deliveries.sh YYYY-MM [YYYY-MM ...]\`" >&2
    exit 2
fi

: "${AIRDNA_DATA_ROOT:?\
set \`AIRDNA_DATA_ROOT\` to point to the root data directory}"
: "${AIRDNA_DATABASE_PATH:?\
set \`AIRDNA_DATABASE_PATH\` to point to the DuckDB database file}"
: "${AIRDNA_HASH_SALT:?\
set \`AIRDNA_HASH_SALT\` for silver-tier pseudonymsed identifiers}"

for delivery_month in "$@"; do
    if [[ ! "$delivery_month" =~ ^[0-9]{4}-(0[1-9]|1[0-2])$ \
        || "$delivery_month" == 0000-* ]]; then
        echo "expected a valid delivery month in YYYY-MM format; got" \
            "${delivery_month}" >&2
        exit 2
    fi
done

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p -- "$(dirname -- "$AIRDNA_DATABASE_PATH")"

marker_name=".$(basename -- "$AIRDNA_DATABASE_PATH").ingestion-incomplete"
incomplete_directory="$(dirname -- "$AIRDNA_DATABASE_PATH")/$marker_name"

mkdir -p -- "$incomplete_directory"

for delivery_month in "$@"; do
    delivery_marker="$incomplete_directory/$delivery_month"
    touch -- "$delivery_marker"
    uv run \
        --project "$project_root" dbt build \
        --project-dir "$project_root/dbt" \
        --profiles-dir "$project_root/dbt" \
        --select path:models/bronze path:models/silver \
        --vars "{\"delivery_month\": \"$delivery_month\"}"
    rm -f -- "$delivery_marker"
done
