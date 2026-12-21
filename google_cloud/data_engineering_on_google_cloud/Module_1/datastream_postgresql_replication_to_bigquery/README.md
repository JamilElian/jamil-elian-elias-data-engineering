# Datastream: PostgreSQL Replication to BigQuery

## Overview

This hands-on lab demonstrates real-time Change Data Capture (CDC) replication from a **Cloud SQL for PostgreSQL 14** instance into **BigQuery** using **Datastream** in Google Cloud. Working in project `qwiklabs-gcp-01-fe0c9f6b75a4` with account `student-01-37b57fef0b95@qwiklabs.net`, the workflow provisions `postgres-db` (`us-east1`, public IP `34.24.178.248`) with logical decoding enabled, seeds `test.example_table` (`4` initial rows) and configures `test_publication` + `test_replication` (`pgoutput`), creates connection profiles (`postgres-cp` and `bigquery-cp`) and starts `test-stream` (`Merge` write mode, `0 seconds` staleness limit), and validates both the initial snapshot (`4` rows) and live `INSERT`, `UPDATE`, and `DELETE` changes (`6` rows after mutations) in BigQuery, finishing with **Score: 100 / 100**[cite: 11, 17, 19, 21, 27, 32, 34, 43, 50, 51, 52, 53].

---

## Lab Objectives

- Provision a Cloud SQL for PostgreSQL 14 instance (`postgres-db`) in `us-east1` with `cloudsql.logical_decoding=on` and Datastream regional IP allowlisting.
- Connect to PostgreSQL via `gcloud sql connect`, create `test.example_table` with `REPLICA IDENTITY DEFAULT`, insert `4` initial records, and configure `test_publication` and `test_replication` (`pgoutput`).
- Enable the Datastream API and create source (`postgres-cp`) and destination (`bigquery-cp`) connection profiles in `us-east1`.
- Create, validate, and start `test-stream` in `Merge` write mode with a `0 seconds` staleness limit.
- Validate initial backfill (`4` rows) and live `INSERT`, `UPDATE`, and `DELETE` replication (`6` final rows) in `test.example_table` in BigQuery[cite: 17, 19, 20, 21, 24, 27, 34, 43, 44, 50, 51, 52].

---

## Architecture & CDC Pipeline

```text
┌────────────────────────────────────────────────────────────────┐
│ Cloud SQL for PostgreSQL 14 (postgres-db | 34.24.178.248)      │
│  ├── Region: us-east1 (us-east1-c) | Flag: logical_decoding=on │
│  ├── Schema & Table: test.example_table (REPLICA IDENTITY DEFAULT)│
│  └── WAL Logical Replication: test_publication + test_replication│
└───────────────────────────────┬────────────────────────────────┘
                                │ IP Allowlisting (us-east1 IPs)
                                │ + postgres-cp (Datastream)
                                ▼
┌────────────────────────────────────────────────────────────────┐
│ Datastream Stream: test-stream (us-east1)                      │
│  ├── Source: postgres-cp (PostgreSQL)                          │
│  ├── Destination: bigquery-cp (BigQuery, us-east1)             │
│  └── Write Mode: Merge | Staleness limit: 0 seconds            │
└───────────────────────────────┬────────────────────────────────┘
                                │ Dynamic Dataset (test)
                                ▼
┌────────────────────────────────────────────────────────────────┐
│ BigQuery Destination: qwiklabs-gcp-01-fe0c9f6b75a4.test        │
│  ├── Table: example_table + datastream_metadata columns        │
│  └── Initial Snapshot (4 rows) → CDC Mutations (6 rows)        │
└────────────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Project & Lab Score** | `qwiklabs-gcp-01-fe0c9f6b75a4` (`GSP1052`) | `us-east1` (`us-east1-c`); completed with **Score: 100 / 100** |
| **Cloud SQL Source** | `postgres-db` (`34.24.178.248:5432`) | `POSTGRES_14`, `db-custom-2-10240`, `cloudsql.logical_decoding=on`, `STATUS: RUNNABLE` |
| **PostgreSQL CDC Objects** | `test.example_table`, `test_publication`, `test_replication` | `4` initial rows (`hello`, `goodbye`, `name`, `other`); `pgoutput` logical slot at `0/1B69EE8` |
| **Datastream Resources** | `postgres-cp`, `bigquery-cp`, `test-stream` | IP allowlisting, encryption `None`, `Merge` write mode, `0 seconds` staleness limit, validation passed |
| **BigQuery CDC Validation** | `test.example_table` | `4` initial rows replicated; `INSERT` (`3`), `UPDATE` (`7`), and `DELETE` (`1`) reflected as `6` rows[cite: 11, 17, 19, 20, 21, 27, 32, 34, 43, 44, 50, 51, 52, 53] |

---

## Source Code (`src/`)

### `src/01_create_cloudsql_postgres.sh`

```bash
gcloud services enable sqladmin.googleapis.com

POSTGRES_INSTANCE=postgres-db
DATASTREAM_IPS=34.74.216.163,34.75.166.194,104.196.6.24,34.73.50.6,35.237.45.20

gcloud sql instances create "${POSTGRES_INSTANCE}" \
  --database-version=POSTGRES_14 \
  --cpu=2 \
  --memory=10GB \
  --authorized-networks="${DATASTREAM_IPS}" \
  --region=us-east1 \
  --root-password=pwd \
  --database-flags=cloudsql.logical_decoding=on

gcloud sql instances describe "${POSTGRES_INSTANCE}" \
  --format="value(ipAddresses.ipAddress)"
```

### `src/02_seed_postgres_and_cdc.sql`

```sql
CREATE SCHEMA IF NOT EXISTS test;

CREATE TABLE IF NOT EXISTS test.example_table (
  id SERIAL PRIMARY KEY,
  text_col VARCHAR(50),
  int_col INT,
  date_col TIMESTAMP
);

ALTER TABLE test.example_table REPLICA IDENTITY DEFAULT;

INSERT INTO test.example_table (text_col, int_col, date_col) VALUES
  ('hello', 0, '2020-01-01 00:00:00'),
  ('goodbye', 1, NULL),
  ('name', -987, NOW()),
  ('other', 2786, '2021-01-01 00:00:00');

CREATE PUBLICATION test_publication FOR ALL TABLES;
ALTER USER postgres WITH REPLICATION;
SELECT PG_CREATE_LOGICAL_REPLICATION_SLOT('test_replication', 'pgoutput');
```

### `src/03_mutate_postgres_cdc.sql`

```sql
INSERT INTO test.example_table (text_col, int_col, date_col) VALUES
  ('abc', 0, '2022-10-01 00:00:00'),
  ('def', 1, NULL),
  ('ghi', -987, NOW());

UPDATE test.example_table
SET int_col = int_col * 2;

DELETE FROM test.example_table
WHERE text_col = 'abc';
```

### `src/04_verify_bigquery_replication.sql`

```sql
SELECT *
FROM test.example_table
ORDER BY id;
```

---

## Directory Structure

```text
datastream_postgresql_replication_to_bigquery/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
├── src/
│   ├── 01_create_cloudsql_postgres.sh
│   ├── 02_seed_postgres_and_cdc.sql
│   ├── 03_mutate_postgres_cdc.sql
│   └── 04_verify_bigquery_replication.sql
└── README.md    # Lab documentation, architecture diagram, SQL/CLI scripts, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Task 1: Creating the Cloud SQL PostgreSQL Database and Replication Setup

1. **Lab Initialization:** Opened **Datastream: PostgreSQL Replication to BigQuery** (`GSP1052`, `Score: 0 / 100`) with credentials `student-01-37b57fef0b95@qwiklabs.net` and project ID `qwiklabs-gcp-01-fe0c9f6b75a4`.
   ![Lab Overview And Credentials](screenshots/01_lab_overview_credentials_gsp1052.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** on the student account welcome page.
   ![Account Welcome Screen](screenshots/02_account_welcome_i_understand.PNG)

3. **Google Cloud Terms Acceptance:** Selected **Spain**, accepted the Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms Acceptance](screenshots/03_gcp_welcome_spain_agree_continue.PNG)

4. **Opening Cloud Shell Modal:** Clicked **Continue** on the Cloud Shell introduction dialog.
   ![Cloud Shell Modal Continue](screenshots/04_cloud_shell_modal_continue.PNG)

5. **Authorizing Cloud Shell:** Clicked **Authorize** to allow Cloud Shell to make Google Cloud API calls.
   ![Cloud Shell Authorize Modal](screenshots/05_cloud_shell_authorize_modal.PNG)

6. **Enabling Cloud SQL Admin API:** Ran `gcloud services enable sqladmin.googleapis.com` in Cloud Shell (`finished successfully.`).
   ![Enable Cloud SQL API](screenshots/06_cloud_shell_enable_sqladmin_api.PNG)

7. **Creating PostgreSQL 14 Instance (`postgres-db`):** Provisioned `postgres-db` (`POSTGRES_14`, `us-east1-c`, `db-custom-2-10240`, `cloudsql.logical_decoding=on`) with authorized Datastream IPs and public IP `34.24.178.248`.
   ![Create Postgres DB Instance](screenshots/07_cloud_shell_create_postgres_db_instance.PNG)

8. **Task 1 Checkpoint Verified:** Completed **Create a database for replication** (*Assessment Completed!*).
   ![Task 1 Verified](screenshots/08_task1_create_database_verified.PNG)

9. **Connecting to PostgreSQL (`psql`):** Ran `gcloud sql connect postgres-db --user=postgres` in Cloud Shell and opened the `postgres=>` prompt.
   ![Connect Psql Postgres DB](screenshots/09_cloud_shell_connect_psql_postgres_db.PNG)

10. **Creating Schema, Table, and Initial Rows:** Created schema `test`, table `test.example_table` with `REPLICA IDENTITY DEFAULT`, and inserted the `4` initial records (`hello`, `goodbye`, `name`, `other`).
    ![Create Schema Table Seed Rows](screenshots/10_psql_create_schema_table_seed_rows.PNG)

11. **Configuring Publication and Replication Slot:** Created `test_publication`, granted replication privilege to `postgres`, and created logical slot `test_replication` (`pgoutput`, `0/1B69EE8`).
    ![Create Publication And Replication Slot](screenshots/11_psql_create_publication_and_replication_slot.PNG)

---

### Task 2: Creating Datastream Connection Profiles and Starting `test-stream`

12. **Opening Navigation Menu:** Clicked **View all products** in the Google Cloud console sidebar.
    ![View All Products](screenshots/12_gcp_nav_view_all_products.PNG)

13. **Navigating to Datastream:** Expanded **Analytics** and selected **Datastream**.
    ![Navigate To Datastream](screenshots/13_gcp_products_analytics_datastream.PNG)

14. **Enabling Datastream API:** Clicked **Enable** on the *Datastream API* product details page.
    ![Enable Datastream API](screenshots/14_datastream_api_enable_page.PNG)

15. **Opening Connection Profiles:** Clicked **+ Create profile** on the *Connection profiles* tab.
    ![Connection Profiles Create](screenshots/15_datastream_connection_profiles_create.PNG)

16. **Selecting PostgreSQL Profile Type:** Selected **PostgreSQL** under *Create a connection profile*.
    ![Select PostgreSQL Profile Type](screenshots/16_datastream_select_postgresql_profile_type.PNG)

17. **Entering `postgres-cp` Connection Settings:** Named the profile `postgres-cp`, set region `us-east1 (South Carolina)`, host `34.24.178.248`, port `5432`, and user `postgres`.
    ![Postgres CP Settings](screenshots/17_datastream_postgres_cp_settings.PNG)

18. **Setting Password and Database:** Entered password `pwd`, database `postgres`, and clicked **Continue**.
    ![Postgres CP Password And Database](screenshots/18_datastream_postgres_cp_password_db.PNG)

19. **Selecting Encryption Type (`None`):** Kept **Encryption type** set to `None` and clicked **Continue**.
    ![Postgres CP Encryption None](screenshots/19_datastream_postgres_cp_encryption_none.PNG)

20. **Configuring IP Allowlisting:** Selected **IP allowlisting**, reviewed the `us-east1 (South Carolina)` public IPs, and clicked **Continue**.
    ![Postgres CP IP Allowlisting](screenshots/20_datastream_postgres_cp_ip_allowlisting.PNG)

21. **Testing and Creating `postgres-cp`:** Clicked **Run test** and **Create** to finish creating the PostgreSQL connection profile.
    ![Postgres CP Test And Create](screenshots/21_datastream_postgres_cp_test_and_create.PNG)

22. **Verifying `postgres-cp` Created:** Confirmed `postgres-cp` (`34.24.178.248 : postgres`, `us-east1 (South Carolina)`) appears in *Connection profiles*.
    ![Postgres CP Created](screenshots/22_datastream_postgres_cp_created.PNG)

23. **Selecting BigQuery Profile Type:** Clicked **+ Create profile** and selected **BigQuery**.
    ![Select BigQuery Profile Type](screenshots/23_datastream_select_bigquery_profile_type.PNG)

24. **Creating `bigquery-cp` Profile:** Entered name `bigquery-cp`, selected region `us-east1 (South Carolina)`, and clicked **Create**.
    ![Create BigQuery CP](screenshots/24_datastream_bigquery_cp_create.PNG)

25. **Opening Create Stream Wizard:** Navigated to *Streams* and clicked **+ Create stream**.
    ![Streams Create Stream](screenshots/25_datastream_streams_create_stream.PNG)

26. **Defining `test-stream` Details:** Entered stream name `test-stream`, region `us-east1 (South Carolina)`, source `PostgreSQL`, and destination `BigQuery`.
    ![Stream Details Test Stream](screenshots/26_datastream_stream_details_test_stream.PNG)

27. **Reviewing Encryption and Prerequisites:** Confirmed *Google-managed encryption key* and clicked **Continue**.
    ![Stream Encryption Continue](screenshots/27_datastream_stream_encryption_continue.PNG)

28. **Defining and Testing Source (`postgres-cp`):** Selected `postgres-cp` (`34.24.178.248 : postgres`), ran connectivity test, and clicked **Continue**.
    ![Stream Define Source Postgres CP](screenshots/28_datastream_stream_define_source_postgres_cp.PNG)

29. **Configuring Replication Slot and Publication:** Entered replication slot `test_replication` and publication `test_publication`.
    ![Stream Configure Source Slot And Publication](screenshots/29_datastream_stream_configure_source_slot_pub.PNG)

30. **Selecting Source Objects (`test` Schema):** Selected the `test` schema (`example_table` and *Future tables*) and clicked **Continue**.
    ![Stream Select Test Schema](screenshots/30_datastream_stream_select_test_schema.PNG)

31. **Defining Destination (`bigquery-cp`):** Selected `bigquery-cp` as destination connection profile and clicked **Continue**.
    ![Stream Define Destination BigQuery CP](screenshots/31_datastream_stream_define_destination_bq_cp.PNG)

32. **Setting BigQuery Dataset Location:** Selected **Region** and `us-east1 (South Carolina)` for the destination dataset.
    ![Stream Destination Location US East1](screenshots/32_datastream_stream_dest_location_us_east1.PNG)

33. **Configuring Write Mode and Staleness Limit:** Set **Stream write mode** to `Merge`, **Staleness limit** to `0 seconds`, and clicked **Continue**.
    ![Stream Write Mode Merge Staleness 0s](screenshots/33_datastream_stream_write_mode_merge_staleness_0s.PNG)

34. **Reviewing Stream Configuration:** Reviewed `test-stream` settings (`Merge`, `Automatic` backfill) and clicked **Run validation**.
    ![Stream Review And Validate](screenshots/34_datastream_stream_review_validate.PNG)

35. **Confirming Validation and Starting Stream:** Verified all validation checks passed and clicked **Create and start** in the confirmation dialog.
    ![Stream Validation Passed Confirm](screenshots/35_datastream_stream_validation_passed_confirm.PNG)

36. **Inspecting Running Stream Details:** Opened `test-stream` details (`us-east1 (South Carolina)`, `Merge`, `0 seconds` staleness limit).
    ![Stream Details Running](screenshots/36_datastream_stream_details_running.PNG)

37. **Task 2 Checkpoint Verified:** Completed **Create the Datastream resources** (*Assessment Completed!*).
    ![Task 2 Verified](screenshots/37_task2_create_datastream_resources_verified.PNG)

---

### Task 3: Viewing Replicated Data in BigQuery

38. **Stream Started and Navigating to BigQuery:** Confirmed `test-stream successfully started` and selected **BigQuery** from the navigation menu.
    ![Stream Started Navigate To BigQuery](screenshots/38_gcp_nav_bigquery_stream_started.PNG)

39. **Inspecting `test.example_table` Preview Tab:** Opened `test.example_table` in BigQuery Explorer, noting the streaming preview message.
    ![Example Table Preview Streaming Note](screenshots/39_bigquery_example_table_preview_empty_note.PNG)

40. **Querying Initial Replicated Rows (`4` Rows):** Executed `SELECT * FROM test.example_table ORDER BY id;`, confirming the `4` initial rows (`hello`, `goodbye`, `name`, `other`) and `datastream_metadata` columns.
    ![Query Initial 4 Rows Replicated](screenshots/40_bigquery_query_initial_4_rows_replicated.PNG)

---

### Task 4: Validating Live CDC Replication of Source Changes to BigQuery

41. **Executing `INSERT`, `UPDATE`, and `DELETE` in PostgreSQL:** Connected to `postgres-db` and ran `INSERT` (`abc`, `def`, `ghi` -> `INSERT 0 3`), `UPDATE int_col=int_col*2` (`UPDATE 7`), and `DELETE WHERE text_col = 'abc'` (`DELETE 1`).
    ![Psql CDC Insert Update Delete](screenshots/41_psql_cdc_insert_update_delete_executed.PNG)

42. **Querying Updated Rows in BigQuery (`6` Rows):** Ran `SELECT * FROM test.example_table ORDER BY id;` (`301 B` processed), confirming `abc` was removed, `def` and `ghi` were added, and `int_col` values were doubled (`6` rows total).
    ![Query CDC Changes 6 Rows](screenshots/42_bigquery_query_cdc_changes_6_rows.PNG)

43. **Lab Completed (`Score: 100 / 100`):** Finished **Datastream: PostgreSQL Replication to BigQuery** (`GSP1052`) with **Score: 100 / 100**.
    ![Lab Completed Score 100](screenshots/43_lab_completed_score_100_end.PNG)
