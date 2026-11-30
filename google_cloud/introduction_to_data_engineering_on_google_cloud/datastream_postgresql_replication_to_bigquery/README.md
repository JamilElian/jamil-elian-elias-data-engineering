# Datastream: PostgreSQL Replication to BigQuery

## Overview

This lab demonstrates how to build a real-time **Change Data Capture (CDC)** and **ELT (Extract, Load, Transform)** replication pipeline from **Cloud SQL for PostgreSQL 14** directly into **BigQuery** using **Google Cloud Datastream** (`ID: GSP1052`). It covers enabling logical decoding on PostgreSQL, creating publications and logical replication slots (`pgoutput`), configuring source and destination connection profiles with regional IP allowlisting, launching a continuous replication stream in `Merge` write mode, and validating both initial backfill and live `INSERT`, `UPDATE`, and `DELETE` events in BigQuery.

---

## Lab Objectives

* Provision a **Cloud SQL for PostgreSQL 14** instance (`postgres-db`) in `us-central1` with `cloudsql.logical_decoding=on` and Datastream regional IP allowlisting.
* Create a sample schema (`test.example_table`), insert baseline records, and configure PostgreSQL logical replication (`test_publication` and slot `test_replication`).
* Enable the **Datastream API** and create source (`postgres-cp`) and destination (`bigquery-cp`) connection profiles.
* Configure, validate, and start a Datastream stream (`test-stream`) replicating `test.example_table` into BigQuery with a `0 seconds` staleness limit.
* Validate initial backfill and real-time CDC mutations (`INSERT`, `UPDATE`, `DELETE`) in BigQuery Studio.

---

## CDC Replication Architecture & Connectivity Matrix

```text
┌─────────────────────────────────────────┐
│     Cloud SQL for PostgreSQL 14         │
│  Instance: postgres-db (136.113.135.83) │
│  Flag: cloudsql.logical_decoding=on     │
│  Publication: test_publication          │
│  Slot: test_replication (pgoutput)      │
└────────────────────┬────────────────────┘
                     │ TCP 5432 (IP Allowlisting: us-central1)
                     ▼
┌─────────────────────────────────────────┐
│         Google Cloud Datastream         │
│  Source Profile: postgres-cp            │
│  Stream: test-stream (Write Mode: Merge)│
│  Destination Profile: bigquery-cp       │
└────────────────────┬────────────────────┘
                     │ Low-latency CDC Streaming (Staleness: 0s)
                     ▼
┌─────────────────────────────────────────┐
│             Google BigQuery             │
│  Dataset: test (Dynamic per schema)     │
│  Table: test.example_table              │
└─────────────────────────────────────────┘
```

### Infrastructure & Replication Summary

| Component | Resource Identifier | Configuration / Details |
| :--- | :--- | :--- |
| **Cloud SQL Instance** | `postgres-db` | `POSTGRES_14`, `2 vCPU / 10 GB RAM`, `us-central1`, Public IP `136.113.135.83`, flag `cloudsql.logical_decoding=on` |
| **Allowlisted Datastream IPs** | `us-central1` CIDR list | `34.72.28.29`, `34.67.234.134`, `34.67.6.157`, `34.72.239.218`, `34.71.242.81` |
| **PostgreSQL CDC Objects** | `test.example_table` | `REPLICA IDENTITY DEFAULT`, publication `test_publication`, logical slot `test_replication` (`pgoutput`) |
| **Source Connection Profile** | `postgres-cp` | Host `136.113.135.83:5432`, user `postgres`, DB `postgres`, encryption `None`, connectivity `IP allowlisting` |
| **Destination Connection Profile** | `bigquery-cp` | Target **BigQuery** in region `us-central1 (Iowa)` |
| **Datastream Stream** | `test-stream` | Source `PostgreSQL` → Destination `BigQuery`, schema `test`, write mode `Merge`, staleness limit `0 seconds` |

---

## Directory Structure

```text
datastream_postgresql_replication_to_bigquery/
├── screenshots/                    # 58 step-by-step execution screenshots (.PNG)
├── src/
│   ├── setup_cloud_sql.sh          # gcloud CLI script provisioning Cloud SQL PostgreSQL 14
│   ├── postgres_cdc_setup.sql      # PostgreSQL schema, publication, replication slot, and DML script
│   └── bigquery_verification.sql   # BigQuery SQL query validating backfill and CDC mutations
└── README.md                       # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/setup_cloud_sql.sh`

```bash
#!/bin/bash
# Enable Cloud SQL Admin API and provision PostgreSQL 14 instance with logical decoding enabled
gcloud services enable sqladmin.googleapis.com

POSTGRES_INSTANCE=postgres-db
DATASTREAM_IPS=34.72.28.29,34.67.234.134,34.67.6.157,34.72.239.218,34.71.242.81

gcloud sql instances create ${POSTGRES_INSTANCE} \
    --database-version=POSTGRES_14 \
    --cpu=2 --memory=10GB \
    --authorized-networks=${DATASTREAM_IPS} \
    --region=us-central1 \
    --root-password pwd \
    --database-flags=cloudsql.logical_decoding=on
```

### `src/postgres_cdc_setup.sql`

```sql
-- 1. Create schema, sample table, set replica identity, and load initial snapshot records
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

-- 2. Configure PostgreSQL publication, user replication privileges, and logical replication slot
CREATE PUBLICATION test_publication FOR ALL TABLES;
ALTER USER POSTGRES WITH REPLICATION;
SELECT PG_CREATE_LOGICAL_REPLICATION_SLOT('test_replication', 'pgoutput');

-- 3. Apply DML changes (INSERT, UPDATE, DELETE) to test real-time CDC replication
INSERT INTO test.example_table (text_col, int_col, date_col) VALUES
    ('abc', 0, '2022-10-01 00:00:00'),
    ('def', 1, NULL),
    ('ghi', -987, NOW());

UPDATE test.example_table SET int_col = int_col * 2;

DELETE FROM test.example_table WHERE text_col = 'abc';
```

### `src/bigquery_verification.sql`

```sql
-- Verify initial backfill and ongoing CDC replicated rows in BigQuery
SELECT *
FROM test.example_table
ORDER BY id;
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Cloud Shell Initialization

1. **Lab Initialization:** Started **Datastream: PostgreSQL Replication to BigQuery** (`ID: GSP1052`) and retrieved temporary credentials (`Project ID: qwiklabs-gcp-04-e0649076113c`).
   ![Lab Setup and Credentials](screenshots/01_lab_setup_and_credentials.PNG)

2. **GCP Account Welcome:** Accepted the initial sandbox account notice (**I understand**).
   ![GCP Account Welcome](screenshots/02_gcp_account_welcome.PNG)

3. **Terms of Service Agreement:** Accepted the Google Cloud Platform Terms of Service (**Agree and continue**).
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service.PNG)

4. **Cloud Console Dashboard:** Verified access to the Google Cloud Console dashboard.
   ![GCP Console Dashboard](screenshots/04_gcp_console_dashboard.PNG)

5. **Checking Active Account:** Activated Cloud Shell and verified the active student account via `gcloud auth list`.
   ![Cloud Shell gcloud auth list](screenshots/05_cloud_shell_gcloud_auth_list.PNG)

6. **Checking Active Project:** Confirmed the active project ID (`qwiklabs-gcp-04-e0649076113c`) via `gcloud config list project`.
   ![Cloud Shell gcloud config list project](screenshots/06_cloud_shell_gcloud_config_list_project.PNG)

---

### Task 1: Create & Configure Cloud SQL for PostgreSQL for Replication

7. **Enabling Cloud SQL Admin API:** Executed `gcloud services enable sqladmin.googleapis.com`.
   ![Cloud Shell Enable sqladmin API Command](screenshots/07_cloud_shell_enable_sqladmin_api_cmd.PNG)

8. **API Activation Confirmed:** Verified successful completion of `sqladmin.googleapis.com` enablement.
   ![Cloud Shell sqladmin API Enabled](screenshots/08_cloud_shell_sqladmin_api_enabled.PNG)

9. **Provisioning `postgres-db` Instance:** Executed `gcloud sql instances create postgres-db` (`POSTGRES_14`, `us-central1`, `DATASTREAM_IPS`, and `cloudsql.logical_decoding=on`).
   ![Cloud Shell Create postgres Instance Running](screenshots/09_cloud_shell_create_postgres_instance_running.PNG)

10. **Cloud SQL Instance Ready:** Confirmed `postgres-db` creation (`STATUS: RUNNABLE`, `PRIMARY_ADDRESS: 136.113.135.83`).
    ![Cloud Shell postgres Instance Created](screenshots/10_cloud_shell_postgres_instance_created.PNG)

11. **Task 1 Checkpoint Verified:** Validated **Create a database for replication** (*Assessment Completed!*).
    ![Task 1 Checkpoint Verified](screenshots/11_task1_checkpoint_verified.PNG)

12. **Connecting via Cloud SQL Proxy:** Connected to `postgres-db` as `postgres` using `gcloud sql connect postgres-db --user=postgres`.
    ![Cloud Shell gcloud sql connect postgres](screenshots/12_cloud_shell_gcloud_sql_connect_postgres.PNG)

13. **Creating Schema, Table & Initial Data:** Created schema `test`, table `test.example_table`, set `REPLICA IDENTITY DEFAULT`, and inserted 4 baseline rows.
    ![psql Create Schema Table and Insert Rows](screenshots/13_psql_create_schema_table_and_insert_rows.PNG)

14. **Configuring Publication & Replication Slot:** Executed `CREATE PUBLICATION test_publication FOR ALL TABLES`, `ALTER USER POSTGRES WITH REPLICATION`, and `PG_CREATE_LOGICAL_REPLICATION_SLOT('test_replication', 'pgoutput')`.
    ![psql Create Publication and Replication Slot Command](screenshots/14_psql_create_publication_and_replication_slot_cmd.PNG)

15. **Logical Replication Slot Confirmed:** Verified creation of `(test_replication,0/1B0A430)`.
    ![psql Logical Replication Slot Created](screenshots/15_psql_logical_replication_slot_created.PNG)

---

### Task 2: Create Datastream Connection Profiles & Start Stream

16. **Navigating to Analytics:** Opened **View all products > Analytics** from the Cloud Console navigation menu.
    ![GCP Navigation All Products Analytics](screenshots/16_gcp_navigation_all_products_analytics.PNG)

17. **Selecting Datastream:** Clicked **Datastream** under Analytics services.
    ![GCP Analytics Select Datastream](screenshots/17_gcp_analytics_select_datastream.PNG)

18. **Enabling Datastream API:** Clicked **Enable** on the Datastream API product page.
    ![Datastream Enable API](screenshots/18_datastream_enable_api.PNG)

19. **Opening Connection Profiles:** Navigated to the **Connection profiles** tab in Datastream.
    ![Datastream Select Connection Profiles](screenshots/19_datastream_select_connection_profiles.PNG)

20. **Initiating Profile Creation:** Clicked **Create profile** to configure the source connection.
    ![Datastream Connection Profiles Create](screenshots/20_datastream_connection_profiles_create.PNG)

21. **Selecting PostgreSQL Profile Type:** Selected **PostgreSQL** as the source connection profile type.
    ![Datastream Select PostgreSQL Profile Type](screenshots/21_datastream_select_postgresql_profile_type.PNG)

22. **Setting Profile Name & Region:** Named the profile `postgres-cp` in region `us-central1 (Iowa)`.
    ![Datastream postgres Profile Name and Region](screenshots/22_datastream_postgres_profile_name_and_region.PNG)

23. **Navigating to Cloud SQL:** Opened **Cloud SQL** from the navigation menu to verify the instance IP address.
    ![GCP Navigation Cloud SQL](screenshots/23_gcp_navigation_cloud_sql.PNG)

24. **Retrieving Public IP Address:** Located `postgres-db` and copied its public IPv4 address (`136.113.135.83`).
    ![Cloud SQL postgres-db Public IP](screenshots/24_cloud_sql_postgres_db_public_ip.PNG)

25. **Entering Host, Port & User:** Entered `136.113.135.83`, port `5432`, and username `postgres`.
    ![Datastream postgres Profile Host Port User](screenshots/25_datastream_postgres_profile_host_port_user.PNG)

26. **Entering Password & Database:** Entered password `pwd` manually and database name `postgres`.
    ![Datastream postgres Profile Password and DB](screenshots/26_datastream_postgres_profile_password_and_db.PNG)

27. **Proceeding to Encryption Settings:** Clicked **Continue** after entering connection settings.
    ![Datastream postgres Profile Connection Continue](screenshots/27_datastream_postgres_profile_connection_continue.PNG)

28. **Selecting Encryption Type:** Selected **None** for source connection encryption and clicked **Continue**.
    ![Datastream postgres Profile Encryption None](screenshots/28_datastream_postgres_profile_encryption_none.PNG)

29. **Selecting IP Allowlisting:** Chose **IP allowlisting** connectivity method (matching the `us-central1` IPs configured on Cloud SQL) and clicked **Continue**.
    ![Datastream postgres Profile IP Allowlisting](screenshots/29_datastream_postgres_profile_ip_allowlisting.PNG)

30. **Preparing Connectivity Test:** Reached the *Test connection profile* step for `postgres-cp`.
    ![Datastream postgres Profile Run Test](screenshots/30_datastream_postgres_profile_run_test.PNG)

31. **Connectivity Test Passed:** Ran the connectivity test (**Test passed**) and clicked **Create**.
    ![Datastream postgres Profile Test Passed](screenshots/31_datastream_postgres_profile_test_passed.PNG)

32. **PostgreSQL Profile Created:** Verified `postgres-cp` listed under Connection profiles and clicked **Create profile** for BigQuery.
    ![Datastream postgres Profile Created](screenshots/32_datastream_postgres_profile_created.PNG)

33. **Selecting BigQuery Profile Type:** Selected **BigQuery** as the destination connection profile type.
    ![Datastream Select BigQuery Profile Type](screenshots/33_datastream_select_bigquery_profile_type.PNG)

34. **Creating `bigquery-cp` Profile:** Configured `bigquery-cp` in region `us-central1 (Iowa)` and clicked **Create**.
    ![Datastream BigQuery Profile Create](screenshots/34_datastream_bigquery_profile_create.PNG)

35. **Navigating to Streams:** Opened the **Streams** tab and clicked **Create stream**.
    ![Datastream Streams Create Stream](screenshots/35_datastream_streams_create_stream.PNG)

36. **Defining Stream Details:** Configured `test-stream` in `us-central1 (Iowa)` with source **PostgreSQL** and destination **BigQuery**.
    ![Datastream Stream Details Name Source Dest](screenshots/36_datastream_stream_details_name_source_dest.PNG)

37. **Confirming Stream Prerequisites:** Verified Google-managed encryption and clicked **Continue**.
    ![Datastream Stream Encryption and Continue](screenshots/37_datastream_stream_encryption_and_continue.PNG)

38. **Defining & Testing Source Profile:** Selected `postgres-cp`, confirmed **Test passed**, and clicked **Continue**.
    ![Datastream Stream Define Test Source](screenshots/38_datastream_stream_define_test_source.PNG)

39. **Configuring Replication Slot & Publication:** Entered replication slot `test_replication` and publication `test_publication`.
    ![Datastream Stream Configure Source Slot Pub](screenshots/39_datastream_stream_configure_source_slot_pub.PNG)

40. **Selecting `test` Schema:** Selected the `test` schema (`example_table` and future tables) and clicked **Continue**.
    ![Datastream Stream Select test Schema](screenshots/40_datastream_stream_select_test_schema.PNG)

41. **Defining Destination Profile:** Selected `bigquery-cp` as the destination connection profile and clicked **Continue**.
    ![Datastream Stream Define Destination](screenshots/41_datastream_stream_define_destination.PNG)

42. **Configuring BigQuery Dataset Location:** Selected **Dataset for each schema** in region `us-central1 (Iowa)`.
    ![Datastream Stream Configure Destination Location](screenshots/42_datastream_stream_configure_destination_location.PNG)

43. **Configuring Write Mode & Staleness:** Set stream write mode to **Merge**, staleness limit to **0 seconds**, and clicked **Continue**.
    ![Datastream Stream Configure Destination Staleness](screenshots/43_datastream_stream_configure_destination_staleness.PNG)

44. **Reviewing Stream Configuration:** Reviewed end-to-end stream settings and clicked **Run validation**.
    ![Datastream Stream Review and Run Validation](screenshots/44_datastream_stream_review_and_run_validation.PNG)

45. **Validation Complete:** Verified all 9 validation checks succeeded and clicked **Create & Start**.
    ![Datastream Stream Validation Complete](screenshots/45_datastream_stream_validation_complete.PNG)

46. **Confirming Stream Start:** Clicked **Create and start** in the confirmation dialog.
    ![Datastream Stream Create and Start Dialog](screenshots/46_datastream_stream_create_and_start_dialog.PNG)

47. **Stream Running:** Verified `test-stream` transitioned to **Stream status: Running**.
    ![Datastream Stream Status Running](screenshots/47_datastream_stream_status_running.PNG)

48. **Task 2 Checkpoint Verified:** Validated **Create the Datastream resources** (*Assessment Completed!*).
    ![Task 2 Checkpoint Verified](screenshots/48_task2_checkpoint_verified.PNG)

---

### Task 3 & Task 4: Validate Initial Backfill & Live CDC Changes in BigQuery

49. **Navigating to BigQuery:** Opened **BigQuery** from the Cloud Console navigation menu.
    ![GCP Navigation BigQuery](screenshots/49_gcp_navigation_bigquery.PNG)

50. **Closing Welcome Box:** Clicked **Done** on the BigQuery Studio welcome dialog.
    ![BigQuery Welcome Dialog Done](screenshots/50_bigquery_welcome_dialog_done.PNG)

51. **Opening BigQuery Studio Explorer:** Expanded the project node `qwiklabs-gcp-04-e0649076113c`.
    ![BigQuery Studio Explorer](screenshots/51_bigquery_studio_explorer.PNG)

52. **Verifying Replicated Dataset & Table:** Confirmed dataset `test` and table `example_table` appeared automatically in BigQuery.
    ![BigQuery Dataset test example_table](screenshots/52_bigquery_dataset_test_example_table.PNG)

53. **Inspecting Table Preview:** Viewed the **Preview** tab of `test.example_table` (displaying *"There is no data to display"* for streaming CDC buffers).
    ![BigQuery example_table Preview No Data](screenshots/53_bigquery_example_table_preview_no_data.PNG)

54. **Querying Initial Backfill Rows:** Executed `SELECT * FROM test.example_table ORDER BY id;` confirming all 4 initial rows (`hello`, `goodbye`, `name`, `other`) replicated with Datastream metadata fields.
    ![BigQuery Query Initial 4 Rows](screenshots/54_bigquery_query_initial_4_rows.PNG)

55. **Reconnecting to PostgreSQL:** Connected back to `postgres-db` via `gcloud sql connect postgres-db --user=postgres`.
    ![Cloud Shell Reconnect postgres-db](screenshots/55_cloud_shell_reconnect_postgres_db.PNG)

56. **Executing CDC Mutations (`INSERT`, `UPDATE`, `DELETE`):** Inserted 3 new rows (`'abc'`, `'def'`, `'ghi'`), doubled `int_col` across all rows, and deleted `'abc'` (`INSERT 0 3`, `UPDATE 7`, `DELETE 1`).
    ![psql Insert Update Delete Changes](screenshots/56_psql_insert_update_delete_changes.PNG)

57. **Verifying Live CDC Replication in BigQuery:** Re-ran `SELECT * FROM test.example_table ORDER BY id;` in BigQuery Studio, confirming all 6 final rows (`id` 1–4 with doubled integers, plus `id` 6 `'def'` and `id` 7 `'ghi'`, and `'abc'` removed).
    ![BigQuery Query Replicated CDC Changes](screenshots/57_bigquery_query_replicated_cdc_changes.PNG)
58. **Lab Completion:** Achieved **Score: 100 / 100** and ended the lab session.
    ![Lab Completed Score 100 End](screenshots/58_lab_completed_score_100_end.PNG)
