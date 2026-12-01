# Lakehouse: Qwik Start (`GSP1040`)

## Overview

This lab demonstrates how to build a unified **Data Lakehouse** architecture on **Google Cloud Platform (GCP)** using **BigLake** (`Lakehouse` tables in BigQuery) over raw CSV datasets stored in **Google Cloud Storage** (`ID: GSP1040`). It covers creating a BigQuery Federation Cloud Resource connection (`us.my-connection`), granting `Storage Object Viewer` IAM access to the connection service account for access delegation, creating and querying a Lakehouse table (`demo_dataset.biglake_table`), enforcing fine-grained column-level security using **Policy Tags** (`biglake-policy`), and upgrading an existing external table (`demo_dataset.external_table`) to a Lakehouse table via `bq` CLI (`bq mkdef` and `bq update`).

---

## Lab Objectives

- Create and configure a Cloud Storage connection resource (`us.my-connection`) in BigQuery Studio and delegate read-only IAM access (`Storage Object Viewer`) to its service account.
- Create dataset `demo_dataset` (`US`) and provision a Lakehouse table (`demo_dataset.biglake_table`) backed by `gs://qwiklabs-gcp-00-6b76e5bd543c/customer.csv` with an explicit JSON schema.
- Query the Lakehouse table through BigQuery Studio to verify full data access prior to policy enforcement.
- Configure column-level access control using policy tag `biglake-policy` (under taxonomy `biglake-taxonomy-5n7yn`) on `address`, `postal_code`, and `phone`, validating `Access Denied` on `SELECT *` and successful projection via `SELECT * EXCEPT(...)`.
- Create a standard external table (`demo_dataset.external_table`) from `invoice.csv` and upgrade it to a Lakehouse table using `bq mkdef`, `bq show`, and `bq update` in Cloud Shell.

---

## Lakehouse Architecture & Governance Matrix

```text
┌───────────────────────────────────────────────────────────┐
│                 Google Cloud Storage (GCS)                │
│  Bucket: gs://qwiklabs-gcp-00-6b76e5bd543c               │
│  Datasets: customer.csv, invoice.csv                      │
└─────────────────────────────┬─────────────────────────────┘
                              │ Access Delegation (roles/storage.objectViewer)
                              ▼
┌───────────────────────────────────────────────────────────┐
│            BigQuery Cloud Resource Connection             │
│  Connection ID: us.my-connection (Multi-region: US)     │
│  Service Account: bqcx-619830980914-kdbh@                 │
│                   gcp-sa-bigquery-condel.iam.gserviceaccount.com
└─────────────────────────────┬─────────────────────────────┘
                              │ Federation & Governance
                              ▼
┌───────────────────────────────────────────────────────────┐
│                 Google BigQuery (Lakehouse)               │
│  Dataset: demo_dataset (US)                               │
│  Tables: biglake_table (Lakehouse + Policy Tags)          │
│          external_table (Upgraded to Lakehouse via CLI)   │
│  Policy Tag: biglake-taxonomy-5n7yn : biglake-policy      │
└───────────────────────────────────────────────────────────┘
```

### Infrastructure & Lakehouse Summary

| Component | Resource Identifier | Configuration / Details |
| :--- | :--- | :--- |
| **Lab Project** | `qwiklabs-gcp-00-6b76e5bd543c` | Temporary student account `student-01-d87dee629f2e@qwiklabs.net` |
| **Cloud Resource Connection** | `us.my-connection` | Type `Agent Platform remote models, remote functions, Lakehouse and Spanner (Cloud Resource)`, location `US` |
| **Connection Service Account** | `bqcx-619830980914-kdbh@gcp-sa-bigquery-condel.iam.gserviceaccount.com` | Granted IAM role `Storage Object Viewer` (`roles/storage.objectViewer`) on project |
| **BigQuery Dataset** | `demo_dataset` | Multi-region `US (multiple regions in United States)` |
| **Lakehouse Table (Customer)** | `demo_dataset.biglake_table` | Source `gs://qwiklabs-gcp-00-6b76e5bd543c/customer.csv` (`CSV`), connection `us.my-connection`, 13-column schema |
| **Column-Level Security** | `biglake-policy` | Taxonomy `biglake-taxonomy-5n7yn` applied to `address`, `postal_code`, and `phone` |
| **Upgraded Lakehouse Table** | `demo_dataset.external_table` | Source `gs://qwiklabs-gcp-00-6b76e5bd543c/invoice.csv` (`CSV`), 9-column schema, upgraded via `bq mkdef` + `bq update` |

---

## Directory Structure

```text
lakehouse_qwik_start/
├── screenshots/                        # 61 step-by-step execution screenshots (.PNG)
├── src/
│   ├── customer_schema.json            # JSON schema definition for biglake_table (customer.csv)
│   ├── invoice_schema.json             # JSON schema definition for external_table (invoice.csv)
│   ├── lakehouse_queries.sql           # BigQuery SQL queries for testing access and column-level security
│   └── upgrade_external_to_lakehouse.sh# Cloud Shell bq CLI script upgrading external_table to Lakehouse
└── README.md                           # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/customer_schema.json`

```json
[
  {
    "name": "customer_id",
    "type": "INTEGER",
    "mode": "REQUIRED"
  },
  {
    "name": "first_name",
    "type": "STRING",
    "mode": "REQUIRED"
  },
  {
    "name": "last_name",
    "type": "STRING",
    "mode": "REQUIRED"
  },
  {
    "name": "company",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "address",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "city",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "state",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "country",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "postal_code",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "phone",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "fax",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "email",
    "type": "STRING",
    "mode": "REQUIRED"
  },
  {
    "name": "support_rep_id",
    "type": "INTEGER",
    "mode": "NULLABLE"
  }
]
```

### `src/invoice_schema.json`

```json
[
  {
    "name": "invoice_id",
    "type": "INTEGER",
    "mode": "REQUIRED"
  },
  {
    "name": "customer_id",
    "type": "INTEGER",
    "mode": "REQUIRED"
  },
  {
    "name": "invoice_date",
    "type": "TIMESTAMP",
    "mode": "REQUIRED"
  },
  {
    "name": "billing_address",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "billing_city",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "billing_state",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "billing_country",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "billing_postal_code",
    "type": "STRING",
    "mode": "NULLABLE"
  },
  {
    "name": "total",
    "type": "NUMERIC",
    "mode": "REQUIRED"
  }
]
```

### `src/lakehouse_queries.sql`

```sql
-- 1. Query all rows and columns from the Lakehouse table
SELECT * FROM `qwiklabs-gcp-00-6b76e5bd543c.demo_dataset.biglake_table`;

-- 2. Query excluding restricted PII columns (address, phone, postal_code)
SELECT * EXCEPT(address, phone, postal_code) FROM `qwiklabs-gcp-00-6b76e5bd543c.demo_dataset.biglake_table`;
```

### `src/upgrade_external_to_lakehouse.sh`

```bash
#!/bin/bash
export PROJECT_ID=$(gcloud config get-value project)

bq mkdef \
--autodetect \
--connection_id=$PROJECT_ID.US.my-connection \
--source_format=CSV \
"gs://$PROJECT_ID/invoice.csv" > /tmp/tabledef.json

cat /tmp/tabledef.json

bq show --schema --format=prettyjson demo_dataset.external_table > /tmp/schema

bq update --external_table_definition=/tmp/tabledef.json --schema=/tmp/schema demo_dataset.external_table
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Cloud Shell Initialization

1. **Lab Initialization:** Started **Lakehouse: Qwik Start** (`ID: GSP1040`) and retrieved temporary credentials (`Project ID: qwiklabs-gcp-00-6b76e5bd543c`).
   ![Lab Setup and Credentials](screenshots/01_lab_setup_and_credentials.PNG)

2. **GCP Account Welcome:** Accepted the initial sandbox account notice (**I understand**).
   ![GCP Account Welcome](screenshots/02_gcp_account_welcome.PNG)

3. **Terms of Service Agreement:** Accepted the Google Cloud Platform Terms of Service (**Agree and continue**).
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service.PNG)

4. **Cloud Console Dashboard:** Verified access to the Google Cloud Console dashboard.
   ![GCP Console Dashboard](screenshots/04_gcp_console_dashboard.PNG)

5. **Cloud Shell Authentication & Project Check:** Activated Cloud Shell and verified the active account and project ID (`qwiklabs-gcp-00-6b76e5bd543c`) via `gcloud auth list` and `gcloud config list project`.
   ![Cloud Shell gcloud auth list](screenshots/05_cloud_shell_gcloud_auth_list.PNG)

---

### Task 1: Create a Connection Resource

6. **Navigating to BigQuery Studio:** Selected **BigQuery > Studio** from the navigation menu.
   ![GCP Navigation BigQuery Studio](screenshots/06_gcp_navigation_bigquery_studio.PNG)

7. **Closing BigQuery Welcome Dialog:** Clicked **Done** on the BigQuery Studio welcome dialog.
   ![BigQuery Welcome Dialog Done](screenshots/07_bigquery_welcome_dialog_done.PNG)

8. **Opening Add Data:** Clicked **+ Add data** in the BigQuery Studio Explorer pane.
   ![BigQuery Explorer Add Data](screenshots/08_bigquery_explorer_add_data.PNG)

9. **Searching Agent Platform:** Searched for and selected **Agent Platform** in data sources.
   ![BigQuery Add Data Search Agent Platform](screenshots/09_bigquery_add_data_search_agent_platform.PNG)

10. **Selecting BigQuery Federation:** Selected **BigQuery Federation** under *Access external data in place*.
    ![BigQuery Agent Platform Federation](screenshots/10_bigquery_agent_platform_federation.PNG)

11. **Selecting Cloud Resource Connection Type:** Selected **Agent Platform remote models, remote functions, Lakehouse and Spanner (Cloud Resource)** as the connection type.
    ![BigQuery Connection Type Cloud Resource](screenshots/11_bigquery_connection_type_cloud_resource.PNG)

12. **Creating `my-connection`:** Entered connection ID `my-connection`, selected **Multi-region** `US (multiple regions in United States)`, and clicked **Create connection**.
    ![BigQuery Create my-connection US](screenshots/12_bigquery_create_my_connection_us.PNG)

13. **Viewing Connections in Explorer:** Expanded external connections and located `my-connection` in location `us`.
    ![BigQuery Explorer Connections my-connection](screenshots/13_bigquery_explorer_connections_my_connection.PNG)

14. **Copying Service Account ID:** Opened `us.my-connection` details and copied the **Service account id** (`bqcx-619830980914-kdbh@gcp-sa-bigquery-condel.iam.gserviceaccount.com`).
    ![BigQuery Connection Info Service Account](screenshots/14_bigquery_connection_info_service_account.PNG)

15. **Task 1 Checkpoint Verified:** Validated **Create the connection resource** (*Assessment completed!*).
    ![Task 1 Checkpoint Verified](screenshots/15_task1_checkpoint_verified.PNG)

---

### Task 2: Set Up Access to a Cloud Storage Data Lake

16. **Navigating to IAM:** Opened **IAM & Admin > IAM** from the navigation menu.
    ![GCP Navigation IAM](screenshots/16_gcp_navigation_iam.PNG)

17. **Opening Grant Access:** Clicked **Grant access** on the project permissions page.
    ![IAM Permissions Grant Access](screenshots/17_iam_permissions_grant_access.PNG)

18. **Selecting Principal and Role:** Entered the connection service account in *New principals* and selected **Cloud Storage > Storage Object Viewer**.
    ![IAM Select Role Storage Object Viewer](screenshots/18_iam_select_role_storage_object_viewer.PNG)

19. **Saving IAM Role Assignment:** Clicked **Save** to grant `Storage Object Viewer` to the connection service account.
    ![IAM Grant Access Save](screenshots/19_iam_grant_access_save.PNG)

20. **Task 2 Checkpoint Verified:** Validated **Set up access to a Cloud Storage data lake** (*Assessment completed!*).
    ![Task 2 Checkpoint Verified](screenshots/20_task2_checkpoint_verified.PNG)

---

### Task 3: Create a Lakehouse Table

21. **Returning to BigQuery Studio:** Navigated back to **BigQuery > Studio** from the navigation menu.
    ![GCP Navigation Return BigQuery Studio](screenshots/21_gcp_navigation_return_bigquery_studio.PNG)

22. **Opening Create Dataset Menu:** Clicked **View actions (⋮)** next to the project ID and selected **Create dataset**.
    ![BigQuery Explorer Create Dataset Menu](screenshots/22_bigquery_explorer_create_dataset_menu.PNG)

23. **Creating `demo_dataset`:** Entered Dataset ID `demo_dataset`, selected **Multi-region** `US (multiple regions in United States)`, and clicked **Create dataset**.
    ![BigQuery Create demo_dataset US](screenshots/23_bigquery_create_demo_dataset_us.PNG)

24. **Opening Create Table Menu:** Clicked **View actions (⋮)** next to `demo_dataset` and selected **Create table**.
    ![BigQuery demo_dataset Create Table Menu](screenshots/24_bigquery_demo_dataset_create_table_menu.PNG)

25. **Selecting Google Cloud Storage Source:** Selected **Google Cloud Storage** under *Create table from* and clicked **Browse**.
    ![BigQuery Create Table Source GCS Browse](screenshots/25_bigquery_create_table_source_gcs_browse.PNG)

26. **Navigating to GCS Bucket:** Located bucket `qwiklabs-gcp-00-6b76e5bd543c` in the file browser.
    ![BigQuery GCS Select Bucket](screenshots/26_bigquery_gcs_select_bucket.PNG)

27. **Selecting `customer.csv`:** Selected `customer.csv` inside the bucket and clicked **Select**.
    ![BigQuery GCS Select customer.csv](screenshots/27_bigquery_gcs_select_customer_csv.PNG)

28. **Configuring Lakehouse Table:** Set table name `biglake_table`, table type **External table**, enabled **Create a Lakehouse table using a Cloud resource connection**, and verified connection ID `us.my-connection`.
    ![BigQuery Create biglake_table Config](screenshots/28_bigquery_create_biglake_table_config.PNG)

29. **Entering Schema JSON:** Enabled **Edit as text** under *Schema*, pasted the 13-column JSON schema, and clicked **Create table**.
    ![BigQuery biglake_table Schema JSON](screenshots/29_bigquery_biglake_table_schema_json.PNG)

30. **Task 3 Checkpoint Verified:** Validated **Create the Lakehouse table** (*Assessment completed!*).
    ![Task 3 Checkpoint Verified](screenshots/30_task3_checkpoint_verified.PNG)

---

### Task 4: Query a Lakehouse Table Through BigQuery

31. **Lakehouse Table Created in Explorer:** Located `biglake_table` under `demo_dataset` in the BigQuery Explorer pane.
    ![BigQuery Explorer biglake_table Created](screenshots/31_bigquery_explorer_biglake_table_created.PNG)

32. **Viewing Table Schema & Query Button:** Opened `biglake_table` (marked as `Lakehouse`) and clicked **Query** on the toolbar.
    ![BigQuery biglake_table Schema View](screenshots/32_bigquery_biglake_table_schema_view.PNG)

33. **Running Full Table Query:** Entered `SELECT * FROM `qwiklabs-gcp-00-6b76e5bd543c.demo_dataset.biglake_table`` and clicked **Run**.
    ![BigQuery Query biglake_table SQL](screenshots/33_bigquery_query_biglake_table_sql.PNG)

34. **Initial Query Results:** Verified all 59 rows and 13 columns returned from `biglake_table`.
    ![BigQuery Query biglake_table Results](screenshots/34_bigquery_query_biglake_table_results.PNG)

---

### Task 5: Set Up Access Control Policies

35. **Navigating to BigQuery Studio:** Selected **BigQuery > Studio** from the navigation menu.
    ![GCP Navigation BigQuery Studio Task 5](screenshots/35_gcp_navigation_bigquery_studio_task5.PNG)

36. **Selecting `biglake_table`:** Selected `demo_dataset > biglake_table` in the Explorer pane.
    ![BigQuery Explorer Select biglake_table](screenshots/36_bigquery_explorer_select_biglake_table.PNG)

37. **Opening Edit Schema:** Clicked the **Edit** dropdown and selected **Edit schema**.
    ![BigQuery biglake_table Edit Schema](screenshots/37_bigquery_biglake_table_edit_schema.PNG)

38. **Selecting Sensitive Columns:** Checked `address`, `postal_code`, and `phone`, then clicked **Add policy tag**.
    ![BigQuery Edit Schema Select Sensitive Columns](screenshots/38_bigquery_edit_schema_select_sensitive_columns.PNG)

39. **Selecting Policy Tag:** Expanded `biglake-taxonomy-5n7yn`, selected `biglake-policy`, and clicked **Select**.
    ![BigQuery Add Policy Tag biglake-policy](screenshots/39_bigquery_add_policy_tag_biglake_policy.PNG)

40. **Policy Tags Attached in Schema Editor:** Verified `biglake-taxonomy-... : biglake-policy` attached to `address`, `postal_code`, and `phone`, then clicked **Save**.
    ![BigQuery Edit Schema Policy Tags Applied](screenshots/40_bigquery_edit_schema_policy_tags_applied.PNG)

41. **Restricted Column Warning Icons:** Verified warning icons on `address`, `postal_code`, and `phone` in the saved table schema and clicked **Query**.
    ![BigQuery Schema Policy Tags Restricted Icons](screenshots/41_bigquery_schema_policy_tags_restricted_icons.PNG)

42. **Running `SELECT *` After Policy Enforcement:** Executed `SELECT * FROM `qwiklabs-gcp-00-6b76e5bd543c.demo_dataset.biglake_table`` to test access control.
    ![BigQuery Query Restricted Columns Run](screenshots/42_bigquery_query_restricted_columns_run.PNG)

43. **Access Denied Error Verified:** Confirmed `Access Denied` on columns protected by policy tag `"biglake-taxonomy-5n7yn : biglake-policy"`.
    ![BigQuery Query Access Denied Policy Tag](screenshots/43_bigquery_query_access_denied_policy_tag.PNG)

44. **Querying Permitted Columns (`EXCEPT`):** Ran `SELECT * EXCEPT(address, phone, postal_code) FROM `qwiklabs-gcp-00-6b76e5bd543c.demo_dataset.biglake_table`` and confirmed all 59 rows returned without restricted columns.
    ![BigQuery Query EXCEPT Restricted Columns Success](screenshots/44_bigquery_query_except_restricted_columns_success.PNG)

---

### Task 6: Upgrade External Tables to Lakehouse Tables

45. **Opening Create Table for External Table:** Clicked **View actions (⋮)** next to `demo_dataset` and selected **Create table**.
    ![BigQuery demo_dataset Create External Table Menu](screenshots/45_bigquery_demo_dataset_create_external_table_menu.PNG)

46. **Selecting GCS Source:** Selected **Google Cloud Storage** under *Create table from* and clicked **Browse**.
    ![BigQuery External Table Source GCS Browse](screenshots/46_bigquery_external_table_source_gcs_browse.PNG)

47. **Navigating to GCS Bucket:** Located bucket `qwiklabs-gcp-00-6b76e5bd543c` in the file browser.
    ![BigQuery GCS Select Bucket Invoice](screenshots/47_bigquery_gcs_select_bucket_invoice.PNG)

48. **Selecting `invoice.csv`:** Selected `invoice.csv` and clicked **Select**.
    ![BigQuery GCS Select invoice.csv](screenshots/48_bigquery_gcs_select_invoice_csv.PNG)

49. **Configuring `external_table`:** Entered table name `external_table` and selected table type **External table** without a Cloud Resource connection.
    ![BigQuery Create external_table Config](screenshots/49_bigquery_create_external_table_config.PNG)

50. **Entering Invoice Schema JSON:** Enabled **Edit as text** under *Schema*, pasted the 9-column JSON schema, and clicked **Create table**.
    ![BigQuery External Table Schema JSON](screenshots/50_bigquery_external_table_schema_json.PNG)

51. **Task 6 External Table Checkpoint Verified:** Validated **Create the external table** (*Assessment completed!*).
    ![Task 6 Create External Table Checkpoint](screenshots/51_task6_create_external_table_checkpoint.PNG)

52. **External Table Created in Explorer:** Confirmed `external_table` appears under `demo_dataset`.
    ![BigQuery Explorer external_table Created](screenshots/52_bigquery_explorer_external_table_created.PNG)

53. **Generating Table Definition (`bq mkdef`):** Ran `bq mkdef` in Cloud Shell with `--autodetect`, `--connection_id=$PROJECT_ID.US.my-connection`, and `--source_format=CSV` for `gs://$PROJECT_ID/invoice.csv` into `/tmp/tabledef.json`.
    ![Cloud Shell bq mkdef tabledef](screenshots/53_cloud_shell_bq_mkdef_tabledef.PNG)

54. **Verifying `/tmp/tabledef.json`:** Inspected `/tmp/tabledef.json` via `cat /tmp/tabledef.json`.
    ![Cloud Shell cat tabledef.json](screenshots/54_cloud_shell_cat_tabledef_json.PNG)

55. **Exporting Table Schema (`bq show`):** Retrieved the schema of `demo_dataset.external_table` into `/tmp/schema` via `bq show --schema --format=prettyjson`.
    ![Cloud Shell bq show schema](screenshots/55_cloud_shell_bq_show_schema.PNG)

56. **Upgrading Table to Lakehouse (`bq update`):** Executed `bq update --external_table_definition=/tmp/tabledef.json --schema=/tmp/schema demo_dataset.external_table`.
    ![Cloud Shell bq update Lakehouse](screenshots/56_cloud_shell_bq_update_lakehouse.PNG)

57. **Task 6 Upgrade Checkpoint Verified:** Validated **Update external table to Lakehouse table** (*Assessment completed!*).
    ![Task 6 Upgrade Lakehouse Checkpoint](screenshots/57_task6_upgrade_lakehouse_checkpoint.PNG)

58. **Navigating to BigQuery Studio:** Selected **BigQuery > Studio** from the navigation menu to verify the upgrade.
    ![GCP Navigation BigQuery Studio Verify](screenshots/58_gcp_navigation_bigquery_studio_verify.PNG)

59. **Selecting `external_table`:** Selected `demo_dataset > external_table` in the Explorer pane.
    ![BigQuery Explorer Select external_table](screenshots/59_bigquery_explorer_select_external_table.PNG)

60. **Verifying Lakehouse Connection ID in Details:** Opened the **Details** tab of `external_table` and verified **Lakehouse** badge and **Connection ID** `qwiklabs-gcp-00-6b76e5bd543c.us.my-connection`.
    ![BigQuery external_table Details Lakehouse Verified](screenshots/60_bigquery_external_table_details_lakehouse_verified.PNG)

61. **Lab Completion:** Completed the lab with **Score: 100 / 100** and clicked **End**.
    ![Lab Completed Score 100](screenshots/61_lab_completed_score_100.PNG)
