# HASP AirDNA ETL

Monthly AirDNA data deliveries in; research-ready Parquet data products out.

HASP AirDNA ETL is the extract-transform-load (ETL) pipeline for the <a href="https://hasp.ac.uk">Healthy and Sustainable Places</a> (HASP) <a href="https://airdna.co">AirDNA</a> data product portfolio. It turns UK-wide short-term rental property information, property performance data (PPD), and guest reviews into data ready for research: <a href="https://getdbt.com">dbt</a> owns transformations and validation, <a href="https://duckdb.org">DuckDB</a> handles processing and warehousing, and Bash keeps the monthly workflow moving.

Work with the results in DuckDB, or pick up the published Safeguarded (Tier II) and Open (Tier 0) Parquet data products.

## Contents

- [Pipeline Overview](#-pipeline-overview)
- [Getting Started](#-getting-started)
- [Data Layout](#-data-layout)
- [Monthly Workflow](#-monthly-workflow)
- [Validation and Recovery](#-validation-and-recovery)
- [Maintenance](#-maintenance)
- [Licence](#️-licence)

## 🧰 Pipeline Overview

| Layer | Purpose |
| --- | --- |
| Bronze | Preserve source fields as strings; normalise headers; append ingestion metadata. |
| Silver | Standardise source fields; apply strict type casts; pseudonymise identifiers. |
| Gold | Select property/review versions; build shared aggregates; calculate open statistics. |
| Products | Export published columns as Parquet data products. |

Want to follow a field from source to output? Start with the models, checks, and column descriptions in [dbt/models](dbt/models/). Macros and their documentation live side-by-side in [dbt/macros](dbt/macros/).

## ⚙️ Getting Started

Bring Bash, Python (>=3.10), and <a href="https://docs.astral.sh/uv/">uv</a> by <a href="https://astral.sh">Astral</a>. From the repository root, use the committed uv lockfile to get set up:

```bash
uv sync --locked
```

Next, set the required environment variables. Set the absolute paths to give the data a home, and set the identifier hash salt:

```bash
export AIRDNA_DATA_ROOT="$HOME/data/airdna/"
export AIRDNA_DATABASE_PATH="$AIRDNA_DATA_ROOT/database/airdna.duckdb"
export AIRDNA_HASH_SALT='replace-with-your-existing-stable-salt'
```

| Variable | Use |
| --- | --- |
| `AIRDNA_DATA_ROOT` | Root directory for landing data, reference data, and data product export. |
| `AIRDNA_DATABASE_PATH` | DuckDB database file. |
| `AIRDNA_HASH_SALT` | Salt for hashing/pseudonymising identifiers. |
| `AIRDNA_MEMORY_LIMIT` | Optional DuckDB memory limit; defaults to `8GB`. |
| `AIRDNA_PRODUCT_ROOT` | Optional data product export destination override; defaults to `$AIRDNA_DATA_ROOT/products/`. The product script sets it automatically to a new release directory. |

**Same salt, every delivery and rebuild.** Changing the salt changes the identifier pseudonyms and breaks identifier consistency across deliveries. Back up your salt with your operating configuration. You need to set the salt if you're loading a new data delivery into the database, but not if you're only building a data product: data product builds read existing data from the silver-layer tables, and so you don't need the salt set at runtime to do this.

Install the pinned dbt package, then check the connection:

```bash
mkdir -p "$(dirname "$AIRDNA_DATABASE_PATH")"
uv run dbt deps --project-dir dbt --profiles-dir dbt
uv run dbt debug --project-dir dbt --profiles-dir dbt
```

The dbt profile also loads DuckDB's <a href="https://duckdb.org/docs/2.0/core_extensions/spatial/overview">spatial extension</a>. On first use, it might need access to the DuckDB extension repository.

## 📦 Data Layout

```text
$AIRDNA_DATA_ROOT/
├── landing/
│   └── drop_month=YYYY-MM/
│       └── *.csv.gz
├── reference/
│   └── <LSOA21-boundary-file>.gpkg
├── database/
│   └── airdna.duckdb
└── products/
    ├── releases/
    │   └── <release>/
    │       ├── safeguarded_daily/
    │       ├── safeguarded_monthly/
    │       ├── safeguarded_yearly/
    │       ├── safeguarded_review_text/
    │       └── open_lsoa_yearly_england_wales/
    └── current -> releases/<release>
```

Your database can live wherever you want; `$AIRDNA_DATABASE_PATH` sets its location. Give each AirDNA data delivery its own `drop_month=YYYY-MM` directory under `$AIRDNA_DATA_ROOT/landing/`. That month is the **delivery month**: January's data delivery (`drop_month=YYYY-01`), for example, contains the year-end data for the preceding December. Observations inside an AirDNA data delivery can cover earlier periods.

The [landing sources](dbt/models/landing/sources.yml) locate gzipped CSV (`.csv.gz`) files using the patterns:

| Source | Pattern |
| --- | --- |
| Property Information | `*property_file*.csv.gz` |
| Daily PPD | `*property_day_file*.csv.gz` |
| Monthly PPD | `*monthly_file*.csv.gz` |
| Guest Review Text | `*review_file*.csv.gz` |

Keep one copy of each input source in each data delivery directory. The patterns above also match duplicates and parallel v3/v4 schema copies of the same data.

To build the Open (Tier 0) data product, download the 2021 lower-layer super output area (LSOA) boundaries for England and Wales from the catalogue entry for the [BFE 2021 Lower-Layer Super Output Area (Boundaries)](https://data.gov.uk/dataset/e3c2a845-550d-4028-9ea4-e6def816579e/bfe-2021-lower-layer-super-output-area-boundary) dataset on <a href="https://data.gov.uk">data.gov.uk</a>. Under **Data Links**, select **GeoPackage**.

Alternatively, download the BFE 2021 Lower-Layer Super Output Area (Boundaries) dataset as a GeoPackage directly with `curl`:

```bash
mkdir -p "$AIRDNA_DATA_ROOT/reference"
curl --fail --location \
  --output "$AIRDNA_DATA_ROOT/reference/2021_LSOA_Boundary_9015359106444036098.gpkg" \
  'https://alpha-ons-geoportal.hub.arcgis.com/api/download/v1/items/8089b2a323c4449a903d0f99cd89f099/geoPackage?layers=3'
```

This saves the GeoPackage under `$AIRDNA_DATA_ROOT/reference/` with the filename expected by the pipeline, replacing any existing file there. If you download the GeoPackage *via* the catalogue entry, use the same destination and filename.

The boundary model transforms the LSOA geometries from EPSG:27700 (British National Grid) to EPSG:4326 (WGS84) format, ready to spatially match property longitude and latitude coordinates.

## 🚀 Monthly Workflow

Two Bash scripts, from delivery to publication:

1. Place the latest monthly AirDNA data delivery under `$AIRDNA_DATA_ROOT/landing/drop_month=YYYY-MM/`.
2. Build and validate bronze and silver:

   ```bash
   scripts/build-deliveries.sh 2026-12
   ```

   Have a few months to catch up on? Pass them in the order you want them to be processed in:

   ```bash
   scripts/build-deliveries.sh 2026-09 2026-10 2026-11
   ```

3. Review any errors / warnings; once you're ready to go ahead, it's time to build, validate, and publish the data products:

   ```bash
   scripts/build-products.sh
   ```

4. Confirm the publication message and inspect the selected release:

   ```bash
   readlink "$AIRDNA_DATA_ROOT/products/current"
   ls "$AIRDNA_DATA_ROOT/products/current/"
   ```

Run one build at a time! Let delivery loading and database population finish before building data products, and pause/stop other database writers while either script is in operation.

[build-products.sh](scripts/build-products.sh) builds and validates gold-layer tables first, then exports all data products into a new release directory and validates them there. Only a successful export command then repoints `products/current` at the new release. Both phases use `--indirect-selection buildable`, so export-to-gold comparisons wait until the exports have been built.

Research-ready data are available at: **`products/current/<product>/<table>.parquet`**.

| Data Product | Files |
| --- | --- |
| `Safeguarded Daily` | `properties.parquet`, `observations.parquet`, `reviews.parquet` |
| `Safeguarded Monthly` | `properties.parquet`, `observations.parquet`, `reviews.parquet` |
| `Safeguarded Yearly` | `properties.parquet`, `observations.parquet`, `reviews.parquet` |
| `Safeguarded Review Text` | `properties.parquet`, `reviews.parquet` |
| `Open Yearly (England & Wales; LSOA21)` | `observations.parquet` |

Each table is exported as a Zstandard-compressed Parquet file. dbt's internal export views read the release files directly, so switching `current` leaves those paths intact.

## 🧪 Validation and Recovery

### Errors vs. Warnings

Data quality tests cover required/non-nullable fields, accepted values, numeric value limits, data delivery and Parquet export integrity, aggregate grains, and open data product suppression rules.

If an error-level test fails, the dbt command and script fail too. If a warning-level test fails, dbt will flag the issue but let the run continue otherwise. Don't forget to review any warnings before publishing/sharing a release!

A failed test doesn't roll back every model already built.

To investigate a failure, start with the console output, `dbt/logs/dbt.log`, and the compiled SQL under `dbt/target/compiled/`.

### Rerunning Data Deliveries

Something went wrong? Fix the data delivery or transformation, then rerun [build-deliveries.sh](scripts/build-deliveries.sh) using the same hash salt. The script replaces only the rows from the specified delivery in the bronze and silver database layers while keeping the rows from all other deliveries intact. If the data delivery rerun finishes successfully this time, rerun [build-products.sh](scripts/build-products.sh) to rebuild and reexport the data products.

Each data delivery build creates a marker under `.<database filename>.ingestion-incomplete/` beside the database, and the marker is cleared if the build finishes successfully. A failed or interrupted data delivery build does not clear its marker, and data product builds won't run so long as any markers are present. This guard only applies to the two scripts: direct dbt commands bypass it.

For a complete, clean rebuild, load all data deliveries sequentially into a new database.

### Restoring a Published Data Product Release

If building the gold layer or exporting a data product fails, the published release remains unchanged; in the latter case, the failed release directory is left available for inspection. Take a look, fix the issue, then rerun [build-products.sh](scripts/build-products.sh). Internal gold layer and data product export views in the database may already have changed, though: `current` identifies the published Parquet snapshot, not a transactional snapshot of the database.

If you need to return to an older publication, check that the chosen release is complete and point `current` back to it:

```bash
ln -sfn 'releases/<release-name>' "$AIRDNA_DATA_ROOT/products/current"
```

This selects the published Parquet files, while database tables and internal gold layer and data product export views keep their existing state.

## 🧹 Maintenance

### Release Cleanup

Keep the release(s) you need and clear out the rest manually. After a successful data product export, check `products/releases/` for deprecated and failed releases. Keep the target of `current`, any releases still in use, and a previous release if you'd like a rollback option.

Wait to verify a successful data product export before clearing failed releases, and remember that data product export views in the database can still point at their files after a failed run.

### Memory Management and Spill Space

DuckDB spills to `${AIRDNA_DATABASE_PATH}.tmp` with a configured allowance of `64GB`. Budget disk space for the database, spill, existing releases, and the new release.

The default memory limit is shared across DuckDB's four threads; it isn't a separate allowance for each thread. dbt runs one model at a time. Spill files can remain until the dbt connection/process exits: do not remove spill files belonging to an active run.

## 🗒️ Licence

HASP AirDNA ETL is free software, distributed under [GPL-3.0-or-later](LICENSE.md).
