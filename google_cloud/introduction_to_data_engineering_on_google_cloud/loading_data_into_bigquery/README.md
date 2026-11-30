# Loading Data into BigQuery

## Overview

This lab covers foundational data ingestion and table creation workflows in **Google BigQuery** using subsets of the **2018 NYC TLC Yellow Taxi Trips** dataset. It demonstrates how to create datasets and native tables from local CSV uploads via the BigQuery Console, append external datasets hosted in **Google Cloud Storage (GCS)** using the `bq` CLI tool, and materialize filtered analytical tables using **DDL (`CREATE TABLE AS SELECT`)** in GoogleSQL.

---

## Lab Objectives

* Create a new BigQuery dataset (`nyctaxi`) within the active Google Cloud project (`qwiklabs-gcp-00-61ca8ded447`).
* Ingest a local CSV subset (`nyc_tlc_yellow_trips_2018_subset_1.csv`) into a native table (`nyctaxi.2018trips`) with automatic schema detection (`--autodetect`).
* Append a second CSV subset hosted in **Google Cloud Storage** (`gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv`) into the existing `nyctaxi.2018trips` table using `bq load --noreplace`.
* Use **DDL (`CREATE TABLE ... AS SELECT`)** with `EXTRACT(Month FROM pickup_datetime) = 1` to create a filtered table (`nyctaxi.january_trips`) and query maximum trip distance metrics.

---

## Data Ingestion Pipeline & Analytical Matrix

```text
[ Local CSV: subset_1.csv ] ──(Console Upload / Auto-detect)──┐
                                                                ▼
[ GCS: .../subset_2.csv ]  ──(bq load --noreplace / Append)──▶ [ BigQuery: nyctaxi.2018trips ]
                                                                │
                                            (DDL: CTAS WHERE Month = 1)
                                                                ▼
                                                     [ BigQuery: nyctaxi.january_trips ]
```

### Dataset, Tables & Ingestion Summary

| Resource | Type / Format | Ingestion Method | Schema & Key Metrics |
| :--- | :--- | :--- | :--- |
| **`nyctaxi`** | BigQuery Dataset | BigQuery Console (`Create dataset`) | Default project location & expiration settings |
| **`nyctaxi.2018trips` (Batch 1)** | Native Table (CSV) | Console Local File Upload (`Auto detect`) | **10,018 rows** \| Query bytes processed: `1.23 MB` \| Max `fare_amount`: **$300.00** |
| **`nyctaxi.2018trips` (Batch 1 + 2)** | Native Table (CSV) | `bq load --source_format=CSV --autodetect --noreplace` | Appended GCS subset (`~2x` rows) \| Query bytes processed: `2.46 MB` \| Top 5 fares updated (`$300.0`, `$275.0`, `$200.0`, `$150.0`, `$150.0`) |
| **`nyctaxi.january_trips`** | Native Table (CTAS) | GoogleSQL DDL (`CREATE TABLE ... AS SELECT`) | Filtered by `EXTRACT(Month FROM pickup_datetime) = 1` \| Max `trip_distance`: **28.04 miles** (`2018-01-11`) |

---

## Directory Structure

```text
loading_data_into_bigquery/
├── screenshots/        # 28 step-by-step execution screenshots (.PNG)
├── src/
│   ├── bq_load_gcs.sh                             # CLI command appending GCS CSV subset into nyctaxi.2018trips
│   └── queries.sql                                # StandardSQL analytical queries and DDL table creation script
│   └── nyc_tlc_yellow_trips_2018_subset_1.csv     # CSV File
└── README.md           # Lab documentation, pipeline architecture, and evidence
```

---

## Source Code (`src/`)

### `src/bq_load_gcs.sh`

```bash
#!/bin/bash
# Append NYC TLC Yellow Trips 2018 subset 2 from Cloud Storage into nyctaxi.2018trips
bq load \
  --source_format=CSV \
  --autodetect \
  --noreplace \
  nyctaxi.2018trips \
  gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv
```

### `src/queries.sql`

```sql
-- 1. List the top 5 most expensive trips in 2018 by fare_amount
#standardSQL
SELECT
  *
FROM
  nyctaxi.2018trips
ORDER BY
  fare_amount DESC
LIMIT 5;

-- 2. Create a derived table containing only January 2018 trips using DDL (CTAS)
#standardSQL
CREATE TABLE
  nyctaxi.january_trips AS
SELECT
  *
FROM
  nyctaxi.2018trips
WHERE
  EXTRACT(Month FROM pickup_datetime) = 1;

-- 3. Find the longest distance traveled in January 2018
#standardSQL
SELECT
  *
FROM
  nyctaxi.january_trips
ORDER BY
  trip_distance DESC
LIMIT 1;
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Console Initialization

1. **Lab Initialization:** Started **Loading data into BigQuery** (`ID: CBL085`) and retrieved temporary project credentials (`Project ID: qwiklabs-gcp-00-61ca8ded447`).
   ![Lab Setup and Credentials](screenshots/01_lab_setup_and_credentials.PNG)

2. **GCP Account Welcome:** Accepted the initial sandbox account notice (**I understand**).
   ![GCP Account Welcome](screenshots/02_gcp_account_welcome.PNG)

3. **Terms of Service Agreement:** Accepted the Google Cloud Platform Terms of Service (**Agree and continue**).
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service.PNG)

4. **Navigating to BigQuery:** Opened **BigQuery** from the Google Cloud Console navigation menu.
   ![GCP Navigation BigQuery](screenshots/04_gcp_navigation_bigquery.PNG)

5. **Closing Welcome Box:** Clicked **Done** on the *Welcome to BigQuery in the Cloud Console* dialog.
   ![BigQuery Welcome Dialog Done](screenshots/05_bigquery_welcome_dialog_done.PNG)

---

### Task 1: Create a New Dataset (`nyctaxi`)

6. **Opening Project Actions Menu:** Clicked the three-dot actions menu (`⋮`) next to `qwiklabs-gcp-00-61ca8ded447` and selected **Create dataset**.
   ![BigQuery Project Actions Create Dataset](screenshots/06_bigquery_project_actions_create_dataset.PNG)

7. **Configuring Dataset ID:** Entered `nyctaxi` as the **Dataset ID**, kept default settings, and clicked **Create dataset**.
   ![BigQuery Create Dataset nyctaxi](screenshots/07_bigquery_create_dataset_nyctaxi.PNG)

8. **Verifying Dataset Creation:** Confirmed `"nyctaxi" created.` and verified `nyctaxi` listed under the project in Explorer.
   ![BigQuery Dataset nyctaxi Created](screenshots/08_bigquery_dataset_nyctaxi_created.PNG)

9. **Task 1 Checkpoint Verified:** Validated **Creating a dataset to store new tables** (*Assessment completed!*).
   ![Task 1 Checkpoint Verified](screenshots/09_task1_checkpoint_verified.PNG)

---

### Task 2: Ingest a New Dataset from a Local CSV (`nyctaxi.2018trips`)

10. **Downloading Local CSV Subset:** Downloaded `nyc_tlc_yellow_trips_2018_subset_1.csv` locally from the lab instructions link.
    ![Task 2 Download NYC Taxi CSV Link](screenshots/10_task2_download_nyc_taxi_csv_link.PNG)

11. **Opening Create Table Wizard:** Clicked the actions menu (`⋮`) next to `nyctaxi` and selected **Create table**.
    ![BigQuery nyctaxi Create Table Menu](screenshots/11_bigquery_nyctaxi_create_table_menu.PNG)

12. **Configuring CSV Upload & Auto-Detect:** Selected **Upload** (`nyc_tlc_yellow_trips_2018_subset_1.csv`), **File format: CSV**, destination table `2018trips`, checked **Auto detect**, and clicked **Create table**.
    ![BigQuery Create Table 2018trips CSV Upload](screenshots/12_bigquery_create_table_2018trips_csv_upload.PNG)

13. **Verifying Table Creation:** Confirmed `"2018trips" created.` beneath the `nyctaxi` dataset.
    ![BigQuery Table 2018trips Created](screenshots/13_bigquery_table_2018trips_created.PNG)

14. **Validating Initial Row Count:** Inspected table details and answered the checkpoint question confirming **10,018** rows ingested.
    ![Task 2 Quiz Row Count 10018](screenshots/14_task2_quiz_row_count_10018.PNG)

15. **Writing Top 5 Expensive Trips Query:** Entered the `#standardSQL` query sorting `nyctaxi.2018trips` by `fare_amount DESC LIMIT 5` (validator estimated `1.23 MB` processed).
    ![BigQuery Query Top 5 Fare Amount Editor](screenshots/15_bigquery_query_top_5_fare_amount_editor.PNG)

16. **Inspecting Query Results:** Executed the query and observed the highest `fare_amount` in the initial subset was **300.0** (`2018-03-12`).
    ![BigQuery Query Top 5 Fare Amount Results](screenshots/16_bigquery_query_top_5_fare_amount_results.PNG)

17. **Validating Highest Fare Amount:** Submitted **300** as the highest fare amount in the year.
    ![Task 2 Quiz Highest Fare 300](screenshots/17_task2_quiz_highest_fare_300.PNG)

18. **Task 2 Checkpoint Verified:** Validated **Ingest a new Dataset from a CSV** (*Assessment completed!*).
    ![Task 2 Checkpoint Verified](screenshots/18_task2_checkpoint_verified.PNG)

---

### Task 3: Append Dataset from Google Cloud Storage via `bq` CLI

19. **Activating Cloud Shell:** Opened the Cloud Shell terminal from the top console toolbar.
    ![BigQuery Activate Cloud Shell Button](screenshots/19_bigquery_activate_cloud_shell_btn.PNG)

20. **Running `bq load` Command:** Executed `bq load --source_format=CSV --autodetect --noreplace nyctaxi.2018trips gs://cloud-training/OCBL013/nyc_tlc_yellow_trips_2018_subset_2.csv` to append the second CSV subset without overwriting existing rows.
    ![Cloud Shell bq load GCS Subset 2](screenshots/20_cloud_shell_bq_load_gcs_subset_2.PNG)

21. **Confirming Load Job Completion:** Verified the BigQuery load job completed successfully (`Current status: DONE`).
    ![Cloud Shell bq load Job Done](screenshots/21_cloud_shell_bq_load_job_done.PNG)

22. **Re-running Top 5 Fares Query:** Re-executed the `ORDER BY fare_amount DESC LIMIT 5` query, noting the query size doubled to `2.46 MB`.
    ![BigQuery Rerun Top 5 Fares After GCS Append](screenshots/22_bigquery_rerun_top_5_fares_after_gcs_append.PNG)

23. **Verifying Updated Top 5 Results:** Confirmed the appended dataset updated the top 5 ranking, introducing new high-fare trips (`275.0` and `200.0`).
    ![BigQuery Updated Top 5 Fares Results](screenshots/23_bigquery_updated_top_5_fares_results.PNG)

24. **Task 3 Checkpoint Verified:** Validated **Ingest a dataset from google cloud storage** (*Assessment completed!*).
    ![Task 3 Checkpoint Verified](screenshots/24_task3_checkpoint_verified.PNG)

---

### Task 4: Create Derived Tables Using DDL (`nyctaxi.january_trips`)

25. **Creating `january_trips` via DDL:** Executed `CREATE TABLE nyctaxi.january_trips AS SELECT * FROM nyctaxi.2018trips WHERE EXTRACT(Month FROM pickup_datetime)=1;` and confirmed table creation.
    ![BigQuery DDL Create Table january_trips](screenshots/25_bigquery_ddl_create_table_january_trips.PNG)

26. **Querying Longest January Trip Distance:** Ran `SELECT * FROM nyctaxi.january_trips ORDER BY trip_distance DESC LIMIT 1`, identifying the longest January trip at **28.04** miles (`2018-01-11`).
    ![BigQuery Query January Longest Trip Distance](screenshots/26_bigquery_query_january_longest_trip_distance.PNG)

27. **Task 4 Checkpoint Verified:** Validated **Create tables from other tables with DDL** (*Assessment completed!*).
    ![Task 4 Checkpoint Verified](screenshots/27_task4_checkpoint_verified.PNG)

28. **Lab Completion:** Completed all tasks with a final score of **40 / 40** and ended the lab session.
    ![Lab Completed Score 40 End](screenshots/28_lab_completed_score_40_end.PNG)
