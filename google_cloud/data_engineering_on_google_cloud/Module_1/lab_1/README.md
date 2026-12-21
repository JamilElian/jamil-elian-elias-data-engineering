# BigQuery Data Engineering Best Practices: Data Quality, Curated DDL & Metadata Inspection

## Overview

This optional practice builds upon the **Loading data into BigQuery** lab (`nyctaxi` dataset in project `qwiklabs-gcp-01-fea1fcd45145`) by applying data engineering best practices in **BigQuery**: auditing data anomalies in `nyctaxi.2018trips` (`155` rows with `trip_distance <= 0`, `20` rows with `fare_amount <= 0`, and `0` rows outside 2018), materializing a curated and deduplicated table (`nyctaxi.january_trips_clean`, `1,509` rows / `194,661` bytes) via idempotent DDL (`CREATE OR REPLACE TABLE` + `QUALIFY ROW_NUMBER()`), inspecting table schemas and metadata with `bq show` in Cloud Shell, and documenting edge cases around append dispositions, date filtering, and explicit schemas vs. `--autodetect`.

---

## Practice Objectives

- Audit `nyctaxi.2018trips` (`20,024` combined rows) for non-positive distances (`155` anomalies), non-positive fares (`20` anomalies), and out-of-range years (`0` anomalies) using `COUNTIF`.
- Materialize a curated table `nyctaxi.january_trips_clean` (`1,509` clean rows) filtered strictly to January 2018 (`EXTRACT(YEAR ...)=2018 AND EXTRACT(MONTH ...)=1`) with valid trip metrics and window-based deduplication using `CAST(... AS NUMERIC)` for exact floating-point partitioning.
- Inspect the 17-column schema and storage metadata (`1,509` rows, `194,661` logical bytes) using `bq show nyctaxi.january_trips_clean` in Cloud Shell.
- Document production pitfalls ("bug-hunt" review) regarding repeated `bq load --noreplace` runs, year-agnostic `EXTRACT(MONTH ...)` filters, and `--autodetect` vs. explicit schemas.

---

## Data Quality & Curation Pipeline

```text
┌──────────────────────────────────────────────────────────────┐
│ Raw Combined Table: nyctaxi.2018trips (20,024 rows)          │
│  └── Subset 1 (Console Upload) + Subset 2 (bq load --noreplace)│
└───────────────────────────────┬──────────────────────────────┘
                                │
                                ▼
┌──────────────────────────────────────────────────────────────┐
│ Step 1: Data Quality & Anomaly Audit (COUNTIF)               │
│  ├── trip_distance <= 0: 155 rows                            │
│  ├── fare_amount <= 0: 20 rows                               │
│  └── pickup/dropoff outside 2018: 0 rows                     │
└───────────────────────────────┬──────────────────────────────┘
                                │
                                ▼
┌──────────────────────────────────────────────────────────────┐
│ Step 2: Curated DDL (CREATE OR REPLACE TABLE)                │
│  └── nyctaxi.january_trips_clean (1,509 rows / 194,661 bytes)│
│        ├── Year = 2018 & Month = 1                           │
│        ├── trip_distance > 0, fare_amount > 0, dropoff >= pickup│
│        └── Deduplicated via QUALIFY ROW_NUMBER() = 1         │
└───────────────────────────────┬──────────────────────────────┘
                                │
                                ▼
┌──────────────────────────────────────────────────────────────┐
│ Step 3: Metadata & Schema Verification                       │
│  ├── CLI: bq show nyctaxi.january_trips_clean (17 columns)   │
│  └── SQL: nyctaxi.INFORMATION_SCHEMA.COLUMNS                 │
└──────────────────────────────────────────────────────────────┘
```

### Practice Summary & Observed Results

| Area | Identifier / Query | Observed Results |
| :--- | :--- | :--- |
| **Anomaly Audit** | `COUNTIF` on `nyctaxi.2018trips` (`625.75 KB` processed) | `Distancia` (`trip_distance <= 0`): `155`; `Importe` (`fare_amount <= 0`): `20`; `Fecha` (outside `2018`): `0` |
| **Curated DDL Table** | `nyctaxi.january_trips_clean` | Filtered to Jan 2018, positive distance/fare, `dropoff >= pickup`, deduplicated with `CAST(... AS NUMERIC)` |
| **Metadata Inspection** | `bq show nyctaxi.january_trips_clean` | `17` columns (`vendor_id` through `dropoff_location_id`), `1,509` total rows, `194,661` total logical bytes |

---

## Source Code (`src/`)

### `src/data_quality_checks.sql`

```sql
#standardSQL
SELECT
  COUNTIF(trip_distance <= 0) AS Distancia,
  COUNTIF(fare_amount <= 0) AS Importe,
  COUNTIF(EXTRACT(YEAR FROM pickup_datetime) != 2018 AND EXTRACT(YEAR FROM dropoff_datetime) != 2018) AS Fecha
FROM
  nyctaxi.2018trips;
```

### `src/create_january_trips_clean.sql`

```sql
#standardSQL
CREATE OR REPLACE TABLE
  nyctaxi.january_trips_clean AS
SELECT
  *
FROM
  nyctaxi.2018trips
WHERE
  EXTRACT(YEAR FROM pickup_datetime) = 2018
  AND EXTRACT(MONTH FROM pickup_datetime) = 1
  AND trip_distance > 0
  AND fare_amount > 0
  AND dropoff_datetime >= pickup_datetime
QUALIFY
  ROW_NUMBER() OVER (
    PARTITION BY
      vendor_id,
      pickup_datetime,
      dropoff_datetime,
      passenger_count,
      CAST(trip_distance AS NUMERIC),
      CAST(fare_amount AS NUMERIC)
    ORDER BY
      pickup_datetime
  ) = 1;
```

### `src/inspect_metadata.sh`

```bash
# Inspect full table metadata and schema in Cloud Shell
bq show nyctaxi.january_trips_clean
```

---

## Directory Structure

```text
bigquery_data_quality_and_curated_ddl/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
│   ├── 01_bigquery_data_quality_countif_anomalies.PNG
│   ├── 02_bigquery_ddl_create_january_trips_clean.PNG
│   ├── 03_cloud_shell_bq_show_january_trips_clean.PNG
│   └── 04_bug_hunt_questions_and_answers.PNG
├── src/
│   ├── create_january_trips_clean.sql
│   ├── data_quality_checks.sql
│   └── inspect_metadata.sh
└── README.md    # Practice documentation, architecture diagram, SQL/CLI scripts, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

1. **Data Quality & Anomaly Audit (`COUNTIF`):** Executed `COUNTIF` checks over `nyctaxi.2018trips` (`625.75 KB` processed), identifying `155` records with `trip_distance <= 0`, `20` records with `fare_amount <= 0`, and `0` records outside `2018`.
   ![BigQuery Data Quality Countif Anomalies](screenshots/01_bigquery_data_quality_countif_anomalies.PNG)

2. **Curated Table Creation (`nyctaxi.january_trips_clean`):** Executed `CREATE OR REPLACE TABLE nyctaxi.january_trips_clean` filtering to January 2018, positive distance and fare, valid dropoff timestamps, and deduplicating via `QUALIFY ROW_NUMBER()` with `CAST(trip_distance AS NUMERIC)` and `CAST(fare_amount AS NUMERIC)`.
   ![BigQuery DDL Create January Trips Clean](screenshots/02_bigquery_ddl_create_january_trips_clean.PNG)

3. **Schema & Metadata Inspection (`bq show`):** Ran `bq show nyctaxi.january_trips_clean` in Cloud Shell, verifying the 17-column schema, `1,509` total rows, and `194,661` logical bytes.
   ![Cloud Shell Bq Show January Trips Clean](screenshots/03_cloud_shell_bq_show_january_trips_clean.PNG)

4. **Bug-Hunt Review Documentation:** Recorded technical answers covering repeated `bq load --noreplace` execution, multi-year pitfalls of `EXTRACT(Month FROM pickup_datetime) = 1`, and explicit schemas vs. `--autodetect`.
   ![Bug Hunt Questions And Answers](screenshots/04_bug_hunt_questions_and_answers.PNG)

---

## Lab Bug-Hunt & Engineering Takeaways

| Question | Technical Explanation |
| :--- | :--- |
| **What happens if `bq load --noreplace` is executed twice in a row?** | In BigQuery, `--noreplace` is equivalent to `write_disposition = WRITE_APPEND` (appending rows if the table already exists, unlike `--replace`, which overwrites it). Running the same command twice in a row throws no error; instead, it reloads the same records from the Cloud Storage CSV file and duplicates those rows in `nyctaxi.2018trips`, inflating the row count and skewing aggregations (`SUM`, `COUNT`, `AVG`). |
| **Why did the lab use `EXTRACT(Month FROM pickup_datetime) = 1`, and what issues would this cause on multi-year tables?** | Because the lab subset already corresponds to `2018`, filtering by month (`= 1`) isolates January of that specific year. In a multi-year table, however, this combines January data from every year (January 2017, 2018, 2019, etc.) into a single table and prevents partition pruning on tables partitioned by `pickup_datetime`. |
| **When is it advisable to define the schema explicitly rather than using `--autodetect`?** | When strict data types are required (e.g., `STRING` for codes/identifiers with leading zeros to prevent losing them or casting to `INT64`, or `NUMERIC`/`BIGNUMERIC` for monetary amounts requiring exact decimal precision rather than `FLOAT64`), when early rows contain nulls or outlier values that cause `--autodetect` to infer an overly restrictive type, or when stabilizing production data contracts against subtle source schema drift. |
