# Query Iceberg tables in Cloud Storage with BigQuery

## Overview

This hands-on lab demonstrates how to use **BigQuery Lakehouse tables** to create and query open-source **Apache Iceberg** tables stored directly in **Cloud Storage**. Working in project `qwiklabs-gcp-04-196420d89a05` with account `student-01-2c3008550edc@qwiklabs.net`, the workflow creates a Cloud Resource connection (`gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds` in `europe-west1`), defines an external Lakehouse table (`cymbal_lake.web_log`) over a CSV file in Cloud Storage, switches the destination bucket to **Uniform** access control, grants the connection service account (`bqcx-265407095710-kszd@gcp-sa-bigquery-condel.iam.gserviceaccount.com`) the **Storage Object User** role, populates an Iceberg table (`cymbal_lake.iceberg_web_log`), and joins it with the native `customers.customer_details` BigQuery table, finishing with **Score: 100 / 100**.

---

## Lab Objectives

- Create a Cloud Resource connection (`gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds`) in `europe-west1` to access Cloud Storage from BigQuery.
- Define an external Lakehouse table (`cymbal_lake.web_log`) pointing to `gs://cloud-training/OCBL462/cymbal_synthetic_weblog_data.csv`.
- Configure **Uniform** bucket-level access on `gcs-bucket-qwiklabs-gcp-04-196420d89a05` and grant **Storage Object User** (`roles/storage.objectUser`) to the connection service account.
- Create and populate an Apache Iceberg table (`cymbal_lake.iceberg_web_log`) in Cloud Storage via BigQuery SQL.
- Query the Iceberg table and join it with the native BigQuery table `customers.customer_details`.

---

## Lakehouse & Iceberg Architecture

```text
┌────────────────────────────────────────────────────────────────┐
│ Cloud Storage (Source & Lakehouse Bucket)                      │
│  ├── Source CSV: cloud-training/OCBL462/                       │
│  │               cymbal_synthetic_weblog_data.csv              │
│  └── Target Bucket: gs://gcs-bucket-qwiklabs-gcp-04-196420d89a05│
│        ├── Access Control: Uniform                             │
│        └── Format: Apache Iceberg (Parquet data + metadata)    │
└───────────────────────────────┬────────────────────────────────┘
                                │ Cloud Resource Connection
                                │ gcs-bucket-..._eds (europe-west1)
                                │ SA: bqcx-265407095710-kszd@...
                                │ IAM: Storage Object User
                                ▼
┌────────────────────────────────────────────────────────────────┐
│ BigQuery Studio (qwiklabs-gcp-04-196420d89a05)                 │
│  ├── External Table: cymbal_lake.web_log                       │
│  ├── Iceberg Table:  cymbal_lake.iceberg_web_log               │
│  └── INNER JOIN customers.customer_details (Native BQ Table)   │
│        └── Unified Lakehouse + Data Warehouse analytics        │
└────────────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Project & Lab Score** | `qwiklabs-gcp-04-196420d89a05` (`europe-west1`) | Account `student-01-2c3008550edc@qwiklabs.net`; completed with **Score: 100 / 100** |
| **Cloud Resource Connection** | `gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds` | Region `europe-west1 (Belgium)`; SA `bqcx-265407095710-kszd@gcp-sa-bigquery-condel.iam.gserviceaccount.com` |
| **Bucket IAM & Access** | `gs://gcs-bucket-qwiklabs-gcp-04-196420d89a05` | Switched to **Uniform** access control; granted **Storage Object User** to connection SA |
| **Iceberg Table & Join** | `cymbal_lake.iceberg_web_log` ⨝ `customers.customer_details` | Populated from `cymbal_lake.web_log` with `table_format = 'ICEBERG'`; joined on `WL.customer_id = CD.id` |

---

## Source Code (`src/`)

### `src/01_create_lakehouse_connection_and_external_table.sh`

```bash
PROJECT_ID="qwiklabs-gcp-04-196420d89a05"
LOCATION="europe-west1"
CONNECTION_ID="gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds"
DATASET_ID="cymbal_lake"
TABLE_ID="web_log"
GCS_URI="gs://cloud-training/OCBL462/cymbal_synthetic_weblog_data.csv"

# 1. Create Cloud Resource connection in BigQuery
bq mk --connection \
  --connection_type=CLOUD_RESOURCE \
  --location="${LOCATION}" \
  --project_id="${PROJECT_ID}" \
  "${CONNECTION_ID}"

# 2. Retrieve the generated connection service account ID
CONNECTION_SA=$(bq show --connection --location="${LOCATION}" --project_id="${PROJECT_ID}" "${CONNECTION_ID}" --format=json | grep -oE 'bqcx-[^"]+@gcp-sa-bigquery-condel\.iam\.gserviceaccount\.com')
echo "Connection Service Account: ${CONNECTION_SA}"

# 3. Create external table definition over CSV in Cloud Storage
bq mkdef \
  --source_format=CSV \
  --autodetect \
  --connection_id="${PROJECT_ID}.${LOCATION}.${CONNECTION_ID}" \
  "${GCS_URI}" > /tmp/web_log_def.json

bq mk --table \
  --project_id="${PROJECT_ID}" \
  --external_table_definition=/tmp/web_log_def.json \
  "${DATASET_ID}.${TABLE_ID}"
```

### `src/02_grant_bucket_uniform_and_iam.sh`

```bash
PROJECT_ID="qwiklabs-gcp-04-196420d89a05"
BUCKET_NAME="gcs-bucket-${PROJECT_ID}"
CONNECTION_SA="bqcx-265407095710-kszd@gcp-sa-bigquery-condel.iam.gserviceaccount.com"

# 1. Switch bucket access control to Uniform
gcloud storage buckets update "gs://${BUCKET_NAME}" \
  --uniform-bucket-level-access

# 2. Grant Storage Object User role to the BigQuery connection service account
gcloud storage buckets add-iam-policy-binding "gs://${BUCKET_NAME}" \
  --member="serviceAccount:${CONNECTION_SA}" \
  --role="roles/storage.objectUser"
```

### `src/03_create_iceberg_table.sql`

```sql
CREATE TABLE cymbal_lake.iceberg_web_log
WITH CONNECTION `projects/qwiklabs-gcp-04-196420d89a05/locations/europe-west1/connections/gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds`
OPTIONS (
  table_format = 'ICEBERG',
  storage_uri = 'gs://gcs-bucket-qwiklabs-gcp-04-196420d89a05'
) AS
SELECT * FROM `cymbal_lake.web_log`;
```

### `src/04_query_iceberg_and_join_customers.sql`

```sql
-- 1. Query the Iceberg table stored in Cloud Storage
SELECT *
FROM cymbal_lake.iceberg_web_log
LIMIT 1000;

-- 2. Join the Iceberg table with native BigQuery customer details
SELECT *
FROM cymbal_lake.iceberg_web_log AS WL
INNER JOIN customers.customer_details AS CD
  ON WL.customer_id = CD.id
LIMIT 1000;
```

---

## Directory Structure

```text
query_iceberg_tables_with_bigquery/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
├── src/
│   ├── 01_create_lakehouse_connection_and_external_table.sh
│   ├── 02_grant_bucket_uniform_and_iam.sh
│   ├── 03_create_iceberg_table.sql
│   └── 04_query_iceberg_and_join_customers.sql
└── README.md    # Lab documentation, architecture diagram, SQL/CLI scripts, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Task 1: Creating the Connection to Cloud Storage

1. **Lab Initialization:** Opened **Querying external data and Iceberg tables** (`Score: 0 / 100`) with credentials `student-01-2c3008550edc@qwiklabs.net` and project ID `qwiklabs-gcp-04-196420d89a05`.
   ![Lab Overview And Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** on the student account welcome page.
   ![Account Welcome Screen](screenshots/02_account_welcome_i_understand.PNG)

3. **Google Cloud Terms Acceptance:** Selected **Spain**, accepted the Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms Acceptance](screenshots/03_gcp_welcome_spain_agree_continue.PNG)

4. **Navigating to BigQuery Studio:** Opened the navigation menu and selected **BigQuery > Studio**.
   ![Navigate To BigQuery Studio](screenshots/04_gcp_nav_bigquery_studio.PNG)

5. **Opening Create Table Dialog:** Clicked the three dots next to `cymbal_lake` in BigQuery Explorer and selected **Create table**.
   ![Dataset Cymbal Lake Create Table](screenshots/05_dataset_cymbal_lake_create_table.PNG)

6. **Configuring External Table Settings:** Configured `web_log` from `cloud-training/OCBL462/cymbal_synthetic_weblog_data.csv` (CSV), set table type to **External table**, and checked **Create a Lakehouse table using a Cloud resource connection**.
   ![Create Table External CSV Lakehouse](screenshots/06_create_table_external_csv_lakehouse.PNG)

7. **Creating Cloud Resource Connection:** Created connection `gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds` in `europe-west1 (Belgium)`.
   ![External Data Source GCS Connection](screenshots/07_external_data_source_gcs_eds_connection.PNG)

8. **Finalizing `web_log` Table Creation:** Selected `europe-west1.gcs-bucket-qwiklabs-gcp-04-196420d89a05_eds` and clicked **Create table**.
   ![Create Table Select Connection](screenshots/08_create_table_select_connection_create.PNG)

9. **Task 1 Checkpoint Verified:** Completed **Create a connection to Cloud Storage** (*Assessment Completed!*).
   ![Task 1 Verified](screenshots/09_task1_create_connection_verified.PNG)

---

### Task 2: Creating and Loading the Iceberg Table in Cloud Storage

10. **Returning to BigQuery Studio:** Navigated to **BigQuery > Studio** to begin Task 2.
    ![Navigate To BigQuery Studio Task 2](screenshots/10_gcp_nav_bigquery_studio_task2.PNG)

11. **Opening Query Editor from `web_log`:** Clicked the three dots next to `web_log` and selected **Query**.
    ![Web Log Menu Select Query](screenshots/11_web_log_menu_select_query.PNG)

12. **Capturing Connection Service Account from Error:** Ran `CREATE TABLE cymbal_lake.iceberg_web_log` and captured the service account ID `bqcx-265407095710-kszd@gcp-sa-bigquery-condel.iam.gserviceaccount.com` from the *Access Denied* message.
    ![Create Iceberg Table Access Denied](screenshots/12_create_iceberg_table_access_denied_sa.PNG)

13. **Navigating to Cloud Storage Buckets:** Opened the navigation menu and selected **Cloud Storage > Buckets**.
    ![Navigate To Cloud Storage Buckets](screenshots/13_gcp_nav_cloud_storage_buckets.PNG)

14. **Editing Bucket Access:** Clicked the three dots next to `gcs-bucket-qwiklabs-gcp-04-196420d89a05` and selected **Edit access**.
    ![Buckets List Edit Access](screenshots/14_buckets_list_edit_access.PNG)

15. **Switching Access Control to Uniform:** Clicked **Switch to uniform** under *Access control*.
    ![Bucket Permissions Switch To Uniform](screenshots/15_bucket_permissions_switch_to_uniform.PNG)

16. **Saving Uniform Access Control:** Selected **Uniform** and clicked **Save**.
    ![Bucket Edit Access Control Uniform](screenshots/16_bucket_edit_access_control_uniform.PNG)

17. **Adding Principal to Bucket:** Confirmed *Uniform: No object-level ACLs enabled* and clicked **+ Add principal**.
    ![Bucket Uniform Add Principal](screenshots/17_bucket_uniform_add_principal.PNG)

18. **Granting Storage Object User Role:** Pasted `bqcx-265407095710-kszd@gcp-sa-bigquery-condel.iam.gserviceaccount.com`, assigned **Storage Object User**, and clicked **Save**.
    ![Bucket Grant Storage Object User](screenshots/18_bucket_grant_storage_object_user.PNG)

19. **Iceberg Table Created Successfully:** Reran `CREATE TABLE cymbal_lake.iceberg_web_log` and confirmed the new Iceberg table was created in `cymbal_lake`.
    ![Iceberg Web Log Created Schema](screenshots/19_iceberg_web_log_created_schema.PNG)

20. **Task 2 Checkpoint Verified:** Completed **Create and load the Iceberg table in Cloud Storage with BigQuery** (*Assessment Completed!*).
    ![Task 2 Verified](screenshots/20_task2_create_iceberg_table_verified.PNG)

---

### Task 3: Querying the Iceberg Table from BigQuery

21. **Navigating to BigQuery Studio for Task 3:** Opened **BigQuery > Studio** to query the Iceberg table.
    ![Navigate To BigQuery Studio Task 3](screenshots/21_gcp_nav_bigquery_studio_task3.PNG)

22. **Querying `cymbal_lake.iceberg_web_log`:** Executed `SELECT * FROM cymbal_lake.iceberg_web_log LIMIT 1000`, returning web log records directly from the Iceberg table in Cloud Storage.
    ![Query Iceberg Web Log Results](screenshots/22_query_iceberg_web_log_results.PNG)

23. **Joining Iceberg Table with Native BigQuery Table:** Executed `INNER JOIN` between `cymbal_lake.iceberg_web_log` and `customers.customer_details` on `WL.customer_id = CD.id`, returning unified customer and web log records.
    ![Join Iceberg Customers Results](screenshots/23_join_iceberg_customers_results.PNG)

24. **Task 3 Checkpoint Verified:** Completed **Query the Iceberg table from BigQuery** (*Assessment Completed!*).
    ![Task 3 Verified](screenshots/24_task3_query_iceberg_verified.PNG)

25. **Lab Completed (`Score: 100 / 100`):** Finished **Querying external data and Iceberg tables** with **Score: 100 / 100**.
    ![Lab Completed Score 100](screenshots/25_lab_completed_score_100_end.PNG)
