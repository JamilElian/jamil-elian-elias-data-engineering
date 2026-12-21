# Federated query with BigQuery

## Overview

This hands-on lab demonstrates how to run **BigQuery federated queries** directly against an operational **AlloyDB for PostgreSQL** database without building complex ETL pipelines. Working in project `qwiklabs-gcp-00-a4adc272b438` with account `student-01-84c62b716884@qwiklabs.net`, the workflow creates an external connection (`AlloyDB-weblog` in `us-east4`) to `cymbal-instance`, grants the connection service account (`service-392934038537@gcp-sa-bigqueryconnection.iam.gserviceaccount.com`) the **AlloyDB Client** and **BigQuery Connection User** IAM roles, executes an `EXTERNAL_QUERY` against `web_log`, and joins live AlloyDB web log data with the native `customers.customer_details` BigQuery table, finishing with **Score: 100 / 100**.

---

## Lab Objectives

- Create a BigQuery external connection (`AlloyDB-weblog`) in `us-east4` linked to the AlloyDB instance `cymbal-cluster/instances/cymbal-instance`.
- Grant the connection's service account **AlloyDB Client** (`roles/alloydb.client`) and **BigQuery Connection User** (`roles/bigquery.connectionUser`) permissions in IAM.
- Query the live `web_log` table in AlloyDB directly from BigQuery Studio using `EXTERNAL_QUERY`.
- Write and execute a federated `INNER JOIN` query combining AlloyDB `web_log` records with the native BigQuery table `customers.customer_details`.

---

## Federated Query Architecture

```text
┌────────────────────────────────────────────────────────────────┐
│ AlloyDB for PostgreSQL (cymbal-cluster / cymbal-instance)      │
│  ├── Region: us-east4 | Database: postgres                     │
│  └── Live Operational Table: web_log                           │
└───────────────────────────────┬────────────────────────────────┘
                                │ BigQuery Connection: AlloyDB-weblog
                                │ SA: service-392934038537@...
                                │ IAM: AlloyDB Client + BQ Connection User
                                ▼
┌────────────────────────────────────────────────────────────────┐
│ BigQuery Studio (qwiklabs-gcp-00-a4adc272b438)                 │
│  ├── EXTERNAL_QUERY("...us-east4.AlloyDB-weblog", "...")       │
│  └── INNER JOIN customers.customer_details (Native BQ Table)   │
│        └── Unified real-time customer + web log analytics      │
└────────────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Project & Lab Score** | `qwiklabs-gcp-00-a4adc272b438` (`us-east4`) | Account `student-01-84c62b716884@qwiklabs.net`; completed with **Score: 100 / 100** |
| **AlloyDB Connection** | `AlloyDB-weblog` (`us-east4`) | Type `AlloyDB`, DB/User `postgres`, instance `cymbal-cluster/instances/cymbal-instance` |
| **IAM Permissions** | `service-392934038537@gcp-sa-bigqueryconnection.iam.gserviceaccount.com` | Granted `AlloyDB Client` and `BigQuery Connection User` at project level |
| **Federated Query Join** | `web_log` ⨝ `customers.customer_details` | `EXTERNAL_QUERY` CTE joined on `C.id = log.customer_id` (`LIMIT 100`) |

---

## Source Code (`src/`)

### `src/01_create_alloydb_connection.sh`

```bash
PROJECT_ID="qwiklabs-gcp-00-a4adc272b438"
LOCATION="us-east4"
CONNECTION_ID="AlloyDB-weblog"
ALLOYDB_INSTANCE="//[alloydb.googleapis.com/projects/$](https://alloydb.googleapis.com/projects/$){PROJECT_ID}/locations/${LOCATION}/clusters/cymbal-cluster/instances/cymbal-instance"

gcloud services enable bigqueryconnection.googleapis.com --project="${PROJECT_ID}"

bq mk --connection \
  --connection_type=CLOUD_RESOURCE \
  --location="${LOCATION}" \
  --project_id="${PROJECT_ID}" \
  "${CONNECTION_ID}"

echo "Configure AlloyDB details (${ALLOYDB_INSTANCE}) and postgres credentials in BigQuery Studio or update via bq."
```

### `src/02_grant_connection_iam.sh`

```bash
PROJECT_ID="qwiklabs-gcp-00-a4adc272b438"
CONNECTION_SA="service-392934038537@gcp-sa-bigqueryconnection.iam.gserviceaccount.com"

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${CONNECTION_SA}" \
  --role="roles/alloydb.client" \
  --condition=None

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${CONNECTION_SA}" \
  --role="roles/bigquery.connectionUser" \
  --condition=None
```

### `src/03_query_alloydb_web_log.sql`

```sql
SELECT *
FROM EXTERNAL_QUERY(
  "qwiklabs-gcp-00-a4adc272b438.us-east4.AlloyDB-weblog",
  "SELECT customer_id, CAST(log_id AS VARCHAR(200)) AS log_id, timestamp, url FROM web_log LIMIT 100"
);
```

### `src/04_federated_join_customers_weblog.sql`

```sql
WITH log AS (
  SELECT customer_id, log_id, timestamp, url
  FROM EXTERNAL_QUERY(
    "qwiklabs-gcp-00-a4adc272b438.us-east4.AlloyDB-weblog",
    "SELECT customer_id, CAST(log_id AS VARCHAR(200)) AS log_id, timestamp, url FROM web_log LIMIT 100"
  )
)
SELECT
  log.customer_id,
  log.timestamp,
  log.url,
  C.*
FROM customers.customer_details AS C
INNER JOIN log
  ON C.id = log.customer_id
ORDER BY C.id
LIMIT 100;
```

---

## Directory Structure

```text
federated_query_with_bigquery/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
├── src/
│   ├── 01_create_alloydb_connection.sh
│   ├── 02_grant_connection_iam.sh
│   ├── 03_query_alloydb_web_log.sql
│   └── 04_federated_join_customers_weblog.sql
└── README.md    # Lab documentation, architecture diagram, SQL/CLI scripts, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Task 1: Creating the Connection to AlloyDB

1. **Lab Initialization:** Opened **Federated query with BigQuery** (`Score: 0 / 100`) with credentials `student-01-84c62b716884@qwiklabs.net`, project ID `qwiklabs-gcp-00-a4adc272b438`, and region `us-east4`.
   ![Lab Overview And Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** on the student account welcome page.
   ![Account Welcome Screen](screenshots/02_account_welcome_i_understand.PNG)

3. **Google Cloud Terms Acceptance:** Selected **Spain**, accepted the Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms Acceptance](screenshots/03_gcp_welcome_spain_agree_continue.PNG)

4. **Navigating to BigQuery Studio:** Opened the navigation menu and selected **BigQuery > Studio**.
   ![Navigate To BigQuery Studio](screenshots/04_gcp_nav_bigquery_studio.PNG)

5. **Opening Add Data:** Clicked **+ Add data** in the BigQuery Studio Explorer pane.
   ![BigQuery Studio Add Data](screenshots/05_bigquery_studio_add_data.PNG)

6. **Selecting Google Cloud AlloyDB:** Filtered by **Databases** and clicked the **Google Cloud AlloyDB** card.
   ![Add Data Databases AlloyDB](screenshots/06_add_data_databases_alloydb.PNG)

7. **Selecting BigQuery Federation:** Clicked **BigQuery Federation** under *Access external data in place*.
   ![AlloyDB Select BigQuery Federation](screenshots/07_alloydb_select_bigquery_federation.PNG)

8. **Configuring `AlloyDB-weblog` Connection:** Entered Connection ID `AlloyDB-weblog`, region `us-east4 (Northern Virginia)`, credentials (`postgres`), database `postgres`, and AlloyDB instance path, then clicked **Create connection**.
   ![External Data Source AlloyDB Weblog](screenshots/08_external_data_source_alloydb_weblog.PNG)

9. **Task 1 Checkpoint Verified:** Completed **Create a connection to AlloyDB** (*Assessment completed!*).
   ![Task 1 Verified](screenshots/09_task1_create_connection_verified.PNG)

---

### Task 2: Setting IAM Permissions for the Connection Service Account

10. **Copying Connection Service Account ID:** Opened `AlloyDB-weblog` under **Connections** and copied `service-392934038537@gcp-sa-bigqueryconnection.iam.gserviceaccount.com`.
    ![Connection Info Service Account ID](screenshots/10_connection_info_service_account_id.PNG)

11. **Navigating to IAM:** Opened the navigation menu and selected **IAM & Admin > IAM**.
    ![Navigate To IAM](screenshots/11_gcp_nav_iam_admin_iam.PNG)

12. **Opening Grant Access Panel:** Clicked **+ Grant access** in the project IAM permissions view.
    ![IAM Permissions Grant Access](screenshots/12_iam_permissions_grant_access.PNG)

13. **Assigning AlloyDB and BigQuery Roles:** Pasted the connection service account ID, assigned **AlloyDB Client** and **BigQuery Connection User**, and clicked **Save**.
    ![IAM Grant Roles AlloyDB BQ User](screenshots/13_iam_grant_roles_alloydb_bq_user.PNG)

14. **Task 2 Checkpoint Verified:** Completed **Set IAM permissions for the connection service account** (*Assessment Completed!*).
    ![Task 2 Verified](screenshots/14_task2_set_iam_permissions_verified.PNG)

---

### Task 3: Running a Federated Query from BigQuery

15. **Policy Updated & Returning to BigQuery Studio:** Confirmed the *Policy updated* notification and navigated back to **BigQuery > Studio**.
    ![Policy Updated Navigate To BigQuery Studio](screenshots/15_iam_policy_updated_nav_bigquery_studio.PNG)

16. **Opening Query Editor from Connection:** Clicked the three dots next to `us-east4.AlloyDB-weblog` and selected **Query**.
    ![Connection Menu Select Query](screenshots/16_connection_menu_select_query.PNG)

17. **Querying AlloyDB `web_log` via `EXTERNAL_QUERY`:** Executed `SELECT * FROM EXTERNAL_QUERY(...)` against `web_log`, returning `customer_id`, `log_id`, `timestamp`, and `url` directly from AlloyDB.
    ![BigQuery External Query Web Log Results](screenshots/17_bigquery_external_query_web_log_results.PNG)

18. **Running Federated `INNER JOIN` Query:** Executed the CTE query joining AlloyDB `web_log` with native BigQuery `customers.customer_details` on `C.id = log.customer_id`, returning combined customer and web log records (`traffic_source`, `created_at`, `zip`, `state`).
    ![BigQuery Federated Join Customers Results](screenshots/18_bigquery_federated_join_customers_results.PNG)

19. **Task 3 Checkpoint Verified:** Completed **Running a federated query from BigQuery** (*Assessment Completed!*).
    ![Task 3 Verified](screenshots/19_task3_federated_query_verified.PNG)

20. **Lab Completed (`Score: 100 / 100`):** Finished **Federated query with BigQuery** with **Score: 100 / 100**.
    ![Lab Completed Score 100](screenshots/20_lab_completed_score_100_end.PNG)
