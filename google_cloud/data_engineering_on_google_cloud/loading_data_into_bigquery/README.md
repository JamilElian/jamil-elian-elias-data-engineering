# Loading data into BigQuery

## Overview

This lab walks through creating a dataset and loading subsets of NYC 2018 yellow taxi trip data into **BigQuery** from a local CSV file, a Cloud Storage URI via the `bq` CLI, and an existing BigQuery table using DDL (`CREATE TABLE AS SELECT`). Working in project `qwiklabs-gcp-01-fea1fcd45145` with account `student-01-3685873c5dce@qwiklabs.net`, the workflow creates dataset `nyctaxi`, uploads a local CSV subset into `nyctaxi.2018trips` (`10,018` rows, top `fare_amount` of `300`), appends a second CSV subset from `gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv` with `bq load --noreplace` (`20,024` total rows), and materializes `nyctaxi.january_trips` filtered to month `1` (`trip_distance` max `28.04`), finishing with **Score: 40 / 40**.

---

## Lab Objectives

- Create dataset `nyctaxi` in BigQuery under project `qwiklabs-gcp-01-fea1fcd45145`.
- Upload a local CSV file into `nyctaxi.2018trips` with schema auto-detection, verify `10,018` rows, and query the top 5 trips by `fare_amount` (`300` highest).
- Append a second subset from `gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv` using `bq load` in Cloud Shell (`--noreplace`) and confirm the row count reaches `20,024`.
- Create `nyctaxi.january_trips` via DDL (`EXTRACT(Month FROM pickup_datetime)=1`) and query the longest January trip by `trip_distance` (`28.04`).

---

## BigQuery Ingestion & DDL Architecture

```text
┌──────────────────────────────────────────────────────────────┐
│ Sources                                                      │
│  ├── Local CSV (nyc_tlc_yellow_trips_2018_subset_1.csv)     │
│  │     └── BigQuery Console Upload (--autodetect)            │
│  └── Cloud Storage (gs://cloud-training/OCBL013/             │
│        nyc_tlc_yellow_trips_2018_subset_2.csv)               │
│        └── Cloud Shell CLI: bq load --noreplace              │
└───────────────────────────────┬──────────────────────────────┘
                                │
                                ▼
┌──────────────────────────────────────────────────────────────┐
│ BigQuery Dataset: qwiklabs-gcp-01-fea1fcd45145.nyctaxi      │
│  ├── nyctaxi.2018trips (10,018 rows -> 20,024 rows)          │
│  │     └── Top fare_amount: 300.0                            │
│  └── nyctaxi.january_trips (DDL: EXTRACT(Month ...)=1)     │
│        └── Longest trip_distance: 28.04                      │
└──────────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Dataset & Project** | `nyctaxi` (`qwiklabs-gcp-01-fea1fcd45145`) | Created in BigQuery Console; completed with **Score: 40 / 40** |
| **Local CSV Ingestion** | `nyctaxi.2018trips` (`nyc_tlc_yellow_trips_2018_subset_1.csv`) | Uploaded as CSV with **Auto detect**; `10,018` rows, top `fare_amount` = `300` |
| **Cloud Storage Append** | `gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv` | Appended via `bq load --source_format=CSV --autodetect --noreplace`; `20,024` rows |
| **DDL Table & Query** | `nyctaxi.january_trips` | Created with `CREATE TABLE ... AS SELECT ... WHERE EXTRACT(Month FROM pickup_datetime)=1`; max `trip_distance` = `28.04` |

---

## Source Code (`src/`)

### `src/load_subset_2.sh`

```bash
bq load \
--source_format=CSV \
--autodetect \
--noreplace  \
nyctaxi.2018trips \
gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv
```

### `src/top_5_expensive_trips.sql`

```sql
#standardSQL
SELECT
  *
FROM
  nyctaxi.2018trips
ORDER BY
  fare_amount DESC
LIMIT  5
```

### `src/create_january_trips.sql`

```sql
#standardSQL
CREATE TABLE
  nyctaxi.january_trips AS
SELECT
  *
FROM
  nyctaxi.2018trips
WHERE
  EXTRACT(Month
  FROM
    pickup_datetime)=1;
```

### `src/longest_january_trip.sql`

```sql
#standardSQL
SELECT
  *
FROM
  nyctaxi.january_trips
ORDER BY
  trip_distance DESC
LIMIT
  1
```

---

## Directory Structure

```text
loading_data_into_bigquery/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
├── src/
│   ├── create_january_trips.sql
│   ├── load_subset_2.sh
│   ├── longest_january_trip.sql
│   └── top_5_expensive_trips.sql
│   └── nyc_tlc_yellow_trips_2018_subset_1.csv
└── README.md    # Lab documentation, architecture diagram, SQL/CLI scripts, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Task 1: Opening BigQuery and Creating the `nyctaxi` Dataset

1. **Lab Initialization:** Opened **Loading data into BigQuery** (`Score: 0 / 40`) with credentials `student-01-3685873c5dce@qwiklabs.net` and project ID `qwiklabs-gcp-01-fea1fcd45145`.
   ![Lab Overview And Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** on the student account welcome page.
   ![Account Welcome Screen](screenshots/02_account_welcome_i_understand.PNG)

3. **Google Cloud Terms Acceptance:** Selected **Spain**, accepted the Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms Acceptance](screenshots/03_gcp_welcome_spain_agree_continue.PNG)

4. **Navigating to BigQuery:** Opened the navigation menu and selected **BigQuery**.
   ![Navigate To BigQuery](screenshots/04_gcp_nav_bigquery_selected.PNG)

5. **Closing BigQuery Welcome Modal:** Clicked **Done** on the *Welcome to BigQuery in the Cloud Console* dialog.
   ![BigQuery Welcome Modal Done](screenshots/05_bigquery_welcome_modal_done.PNG)

6. **Opening Create Dataset Menu:** Clicked the actions menu next to project `qwiklabs-gcp-01-fea1fcd...` and selected **Create dataset**.
   ![Project Menu Create Dataset](screenshots/06_bigquery_project_menu_create_dataset.PNG)

7. **Configuring `nyctaxi` Dataset:** Entered Dataset ID `nyctaxi` and clicked **Create dataset**.
   ![Create Dataset Nyctaxi](screenshots/07_bigquery_create_dataset_nyctaxi.PNG)

8. **Task 1 Checkpoint Verified:** Completed **Creating a dataset to store new tables** (*Assessment completed!*).
   ![Task 1 Verified](screenshots/08_task1_create_dataset_verified.PNG)

---

### Task 2: Ingesting a Local CSV into `nyctaxi.2018trips` and Querying Top Fares

9. **Dataset Created (`nyctaxi`):** Confirmed `"nyctaxi" created.` and located **+ Create Table** inside the `nyctaxi` dataset view.
   ![Nyctaxi Dataset Create Table](screenshots/09_bigquery_nyctaxi_dataset_create_table.PNG)

10. **Uploading Local CSV (`2018trips`):** Selected **Upload** (`nyc_tlc_yellow_trips_2018_subset_1.csv`), set file format to **CSV**, entered destination table `2018trips` under `nyctaxi`, checked **Auto detect**, and clicked **Create table**.
    ![Create Table 2018trips Upload CSV](screenshots/10_bigquery_create_table_2018trips_upload_csv.PNG)

11. **Previewing `2018trips` (`10,018` Rows):** Confirmed `"2018trips" created.` and inspected loaded columns in **Preview** (`1 - 50 of 10018`).
    ![2018trips Preview 10018 Rows](screenshots/11_bigquery_2018trips_preview_10018_rows.PNG)

12. **Row Count Check (`10,018`):** Answered *How many rows are in the table?* with `10,018`.
    ![Row Count Check 10018](screenshots/12_quiz_row_count_10018_correct.PNG)

13. **Querying Top 5 Most Expensive Trips:** Ran `SELECT * FROM nyctaxi.2018trips ORDER BY fare_amount DESC LIMIT 5`, observing a highest `fare_amount` of `300.0`.
    ![Query Top 5 Fare Amount 300](screenshots/13_bigquery_query_top5_fare_amount_300.PNG)

14. **Highest Fare Check (`300`):** Answered *What was the highest fare amount in the year?* with `300`.
    ![Highest Fare Check 300](screenshots/14_quiz_highest_fare_300_correct.PNG)

15. **Task 2 Checkpoint Verified:** Completed **Ingest a new Dataset from a CSV** (*Assessment completed!*).
    ![Task 2 Verified](screenshots/15_task2_ingest_csv_verified.PNG)

---

### Task 3: Appending a Cloud Storage CSV via `bq load`

16. **Running `bq load` in Cloud Shell:** Entered `bq load --source_format=CSV --autodetect --noreplace nyctaxi.2018trips gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv` in Cloud Shell.
    ![Cloud Shell Bq Load Command](screenshots/16_cloud_shell_bq_load_subset2_command.PNG)

17. **Load Job Completed (`DONE`):** Verified job `bqjob_r6b8bd12342ba89ab_000001a27adcfee3_1` finished with `Current status: DONE`.
    ![Cloud Shell Bq Load Done](screenshots/17_cloud_shell_bq_load_job_done.PNG)

18. **Updated Row Count (`20,024`):** Checked **Details** on `nyctaxi.2018trips` and confirmed *Number of rows* increased to `20,024` (`2.46 MB`).
    ![2018trips Details 20024 Rows](screenshots/18_bigquery_2018trips_details_20024_rows.PNG)

19. **Re-running Top 5 Fare Query:** Re-executed `ORDER BY fare_amount DESC LIMIT 5` (`2.46 MB` processed) after appending the second subset.
    ![Query Top 5 Fare After Append](screenshots/19_bigquery_query_top5_fare_after_append.PNG)

20. **Task 3 Checkpoint Verified:** Completed **Ingest a dataset from google cloud storage** (*Assessment completed!*).
    ![Task 3 Verified](screenshots/20_task3_ingest_gcs_verified.PNG)

---

### Task 4: Creating `nyctaxi.january_trips` with DDL and Finding Longest Distance

21. **DDL Table Creation (`january_trips`):** Executed `CREATE TABLE nyctaxi.january_trips AS SELECT * FROM nyctaxi.2018trips WHERE EXTRACT(Month FROM pickup_datetime)=1;` and verified `january_trips` created under `nyctaxi`.
    ![DDL Create January Trips Completed](screenshots/21_bigquery_ddl_create_january_trips_completed.PNG)

22. **Longest January Trip (`28.04`):** Executed `SELECT * FROM nyctaxi.january_trips ORDER BY trip_distance DESC LIMIT 1`, returning a trip on `2018-01-11 09:30:17 UTC` with `trip_distance` = `28.04`.
    ![Query January Longest Distance 28.04](screenshots/22_bigquery_query_january_longest_distance_28_04.PNG)

23. **Task 4 Checkpoint Verified:** Completed **Create tables from other tables with DDL** (*Assessment completed!*).
    ![Task 4 Verified](screenshots/23_task4_create_tables_ddl_verified.PNG)

24. **Lab Completed (`Score: 40 / 40`):** Completed **Loading data into BigQuery** with **Score: 40 / 40**.
    ![Lab Completed Score 40](screenshots/24_lab_completed_score_40_end.PNG)
