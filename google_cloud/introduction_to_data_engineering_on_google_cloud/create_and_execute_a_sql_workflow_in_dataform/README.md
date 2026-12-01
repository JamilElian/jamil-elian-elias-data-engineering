# Create and execute a SQL workflow in Dataform (`OCBL431`)

## Overview

This lab demonstrates how to create, configure, and execute a declarative **SQL workflow** in **Google Cloud Dataform** to build data models and load transformed data into **BigQuery** (`ID: OCBL431`). It covers provisioning a Dataform repository (`quickstart-repository`) in `us-central1`, initializing a development workspace (`quickstart-workspace`), defining SQLX transformation assets (`quickstart-source` view and `quickstart-table` table with `${ref(...)}` dependency resolution), granting required BigQuery IAM roles to the Dataform service account, executing the workflow into the `dataform` dataset, and inspecting execution logs.

---

## Lab Objectives

- Create a Dataform repository (`quickstart-repository`) in `us-central1` and note the generated Dataform service account.
- Create and initialize a development workspace (`quickstart-workspace`).
- Define a SQLX view (`definitions/quickstart-source.sqlx`) producing sample fruit counts via `UNION ALL`.
- Define a SQLX table (`definitions/quickstart-table.sqlx`) aggregating `count` by `fruit` while referencing `${ref("quickstart-source")}`.
- Grant `BigQuery Job User`, `BigQuery Data Editor`, and `BigQuery Data Viewer` IAM roles to the Dataform service account.
- Execute the SQL workflow (`Start execution` > `Execute actions`) and inspect execution history in **Executions**.

---

## Dataform Workflow Architecture & Summary

```text
┌───────────────────────────────────────────────────────────┐
│               Google Cloud Dataform (`us-central1`)       │
│  Repository: quickstart-repository                        │
│  Workspace:  quickstart-workspace                         │
│  Assets:     definitions/quickstart-source.sqlx (View)    │
│              definitions/quickstart-table.sqlx  (Table)   │
└─────────────────────────────┬─────────────────────────────┘
                              │ IAM Roles: Job User, Data Editor, Data Viewer
                              │ Execution: Execute actions (4 actions)
                              ▼
┌───────────────────────────────────────────────────────────┐
│                 Google BigQuery (`us-central1`)           │
│  Target Dataset: dataform                                 │
│  Objects:        dataform.quickstart-source (View)        │
│                  dataform.quickstart-table  (Table)       │
└───────────────────────────────────────────────────────────┘
```

### Infrastructure & Workflow Summary

| Component | Resource Identifier | Configuration / Details |
| :--- | :--- | :--- |
| **Lab Project** | `qwiklabs-gcp-04-a12beabb5add` | Temporary student account `student-01-791baf791d19@qwiklabs.net` |
| **Dataform Repository** | `quickstart-repository` | Region `us-central1 (Iowa)`, default Dataform service account |
| **Dataform Service Account** | `service-688414287010@gcp-sa-dataform.iam.gserviceaccount.com` | Granted `BigQuery Job User`, `BigQuery Data Editor`, and `BigQuery Data Viewer` |
| **Development Workspace** | `quickstart-workspace` | Initialized with default configuration (`first_view.sqlx`, `second_view.sqlx`, `workflow_settings.yaml`) |
| **Source View Asset** | `definitions/quickstart-source.sqlx` | `type: "view"`, returns `fruit` and `count` for `apples`, `oranges`, `pears`, and `bananas` |
| **Target Table Asset** | `definitions/quickstart-table.sqlx` | `type: "table"`, aggregates `SUM(count) as count` from `${ref("quickstart-source")}` grouped by `1` |
| **Workflow Execution** | `Execute actions` (`4 actions`) | Completed in `10s` (`Dec 1, 2026, 8:24:41PM`), outputting to BigQuery dataset `dataform` |

---

## Directory Structure

```text
create_and_execute_sql_workflow_in_dataform/
├── screenshots/                        # 36 step-by-step execution screenshots (.PNG)
├── src/
│   ├── quickstart-source.sqlx          # SQLX view definition for source fruit dataset
│   ├── quickstart-table.sqlx           # SQLX aggregated table definition referencing quickstart-source
│   └── verify_dataform_output.sql      # BigQuery SQL queries to inspect materialized view and table
└── README.md                           # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/quickstart-source.sqlx`

```sqlx
config {
  type: "view"
}

SELECT
  "apples" AS fruit,
  2 AS count
UNION ALL
SELECT
  "oranges" AS fruit,
  5 AS count
UNION ALL
SELECT
  "pears" AS fruit,
  1 AS count
UNION ALL
SELECT
  "bananas" AS fruit,
  0 AS count
```

### `src/quickstart-table.sqlx`

```sqlx
config {
  type: "table"
}

SELECT
  fruit,
  SUM(count) as count
FROM ${ref("quickstart-source")}
GROUP BY 1
```

### `src/verify_dataform_output.sql`

```sql
-- Verify the view and materialized table created in the BigQuery 'dataform' dataset
SELECT *
FROM `qwiklabs-gcp-04-a12beabb5add.dataform.quickstart-source`
ORDER BY fruit;

SELECT *
FROM `qwiklabs-gcp-04-a12beabb5add.dataform.quickstart-table`
ORDER BY fruit;
```

---

## Step-by-Step Execution & Verification Evidence

### Setup & Repository Creation (Task 1)

1. **Lab Initialization:** Started **Create and execute a SQL workflow in Dataform** (`ID: OCBL431`) and retrieved credentials (`Project ID: qwiklabs-gcp-04-a12beabb5add`).
   ![Lab Setup and Credentials](screenshots/01_lab_setup_and_credentials.PNG)

2. **GCP Account Welcome:** Accepted the initial sandbox account notice (**I understand**).
   ![GCP Account Welcome](screenshots/02_gcp_account_welcome.PNG)

3. **Terms of Service Agreement:** Selected country (`Spain`), accepted the Google Cloud Platform Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service.PNG)

4. **Navigating to Dataform:** Opened the navigation menu, expanded **BigQuery**, and selected **Dataform**.
   ![GCP Navigation BigQuery Dataform](screenshots/04_gcp_navigation_bigquery_dataform.PNG)

5. **Empty Dataform View:** Opened Dataform and clicked **Create repository**.
   ![Dataform Empty Create Repository](screenshots/05_dataform_empty_create_repository.PNG)

6. **Configuring Repository:** Entered Repository ID `quickstart-repository`, selected Region `us-central1 (Iowa)`, and clicked **Create**.
   ![Dataform Create Repository Config](screenshots/06_dataform_create_repository_config.PNG)

7. **Repository Created & Service Account:** Confirmed repository creation, noted the Dataform service account (`service-688414287010@gcp-sa-dataform.iam.gserviceaccount.com`), and clicked **Go to repositories**.
   ![Dataform Repository Created Service Account](screenshots/07_dataform_repository_created_service_account.PNG)

8. **Task 1 Checkpoint Verified:** Validated **Create a Dataform repository** (*Assessment Completed!*, Score: 20 / 80).
   ![Task 1 Checkpoint Verified](screenshots/08_task1_checkpoint_verified.PNG)

---

### Development Workspace Creation & Initialization (Task 2)

9. **Repositories List:** Verified `quickstart-repository` in `us-central1` on the Dataform repositories page.
   ![Dataform Repositories List Quickstart](screenshots/09_dataform_repositories_list_quickstart.PNG)

10. **Opening Repository:** Entered `quickstart-repository` and clicked **Create development workspace**.
    ![Dataform Repository Create Workspace](screenshots/10_dataform_repository_create_workspace.PNG)

11. **Configuring Workspace:** Entered Workspace ID `quickstart-workspace` and clicked **Create**.
    ![Dataform Create Workspace Config](screenshots/11_dataform_create_workspace_config.PNG)

12. **Workspaces List:** Located `quickstart-workspace` under *Development Workspaces* and opened it.
    ![Dataform Workspaces List Quickstart](screenshots/12_dataform_workspaces_list_quickstart.PNG)

13. **Initializing Workspace:** Opened `quickstart-workspace` and clicked **Initialize workspace**.
    ![Dataform Workspace Initialize](screenshots/13_dataform_workspace_initialize.PNG)

14. **Task 2 Checkpoint Verified:** Validated **Create a Dataform workspace** (*Assessment Completed!*, Score: 20 / 80).
    ![Task 2 Checkpoint Verified](screenshots/14_task2_checkpoint_verified.PNG)

---

### Defining SQLX View & Table Assets (Task 3 & Task 4)

15. **Creating View File Menu:** Expanded `definitions` in the initialized workspace, opened its menu, and clicked **Create file**.
    ![Dataform Definitions Create File Menu](screenshots/15_dataform_definitions_create_file_menu.PNG)

16. **Entering `quickstart-source.sqlx` Path:** Entered `definitions/quickstart-source.sqlx` and clicked **Create file**.
    ![Dataform Create quickstart-source Path](screenshots/16_dataform_create_quickstart_source_path.PNG)

17. **Empty `quickstart-source.sqlx` Editor:** Opened the newly created `definitions/quickstart-source.sqlx` file.
    ![Dataform Editor quickstart-source Empty](screenshots/17_dataform_editor_quickstart_source_empty.PNG)

18. **Defining View in SQLX:** Configured `type: "view"` with the fruit `UNION ALL` query and confirmed compilation (`Compiled`, Type: `View`).
    ![Dataform Editor quickstart-source SQLX](screenshots/18_dataform_editor_quickstart_source_sqlx.PNG)

19. **Creating Table File Menu:** Opened the menu on `definitions` and clicked **Create file** to create the table definition.
    ![Dataform Definitions Create Table Menu](screenshots/19_dataform_definitions_create_table_menu.PNG)

20. **Entering `quickstart-table.sqlx` Path:** Entered `definitions/quickstart-table.sqlx` and clicked **Create file**.
    ![Dataform Create quickstart-table Path](screenshots/20_dataform_create_quickstart_table_path.PNG)

21. **Defining Table with `${ref(...)}`:** Configured `type: "table"` with `SUM(count) as count` from `${ref("quickstart-source")}` (`GROUP BY 1`) and verified dependency resolution (`dataform.quickstart-source`).
    ![Dataform Editor quickstart-table SQLX](screenshots/21_dataform_editor_quickstart_table_sqlx.PNG)

22. **Pre-Execution Query Notice:** Observed the expected message when previewing before workflow execution (`Dataset ...:dataform was not found in location US`).
    ![Dataform Run quickstart-table Dataset Not Found](screenshots/22_dataform_run_quickstart_table_dataset_not_found.PNG)

---

### Granting BigQuery IAM Access to Dataform (Task 5)

23. **Navigating to IAM:** Opened the navigation menu and selected **IAM & Admin > IAM**.
    ![GCP Navigation IAM Admin](screenshots/23_gcp_navigation_iam_admin.PNG)

24. **Opening Grant Access:** Viewed project permissions (*View by principals*) and clicked **Grant access**.
    ![IAM Permissions View Grant Access](screenshots/24_iam_permissions_view_grant_access.PNG)

25. **Adding Dataform Service Account & First Role:** Entered `service-688414287010@gcp-sa-dataform.iam.gserviceaccount.com` and selected **BigQuery Job User**.
    ![IAM Grant Access Select BigQuery Job User](screenshots/25_iam_grant_access_select_bigquery_job_user.PNG)

26. **Assigning All Three BigQuery Roles:** Added **BigQuery Data Editor** and **BigQuery Data Viewer** alongside **BigQuery Job User**, then clicked **Save**.
    ![IAM Grant Access Three BigQuery Roles](screenshots/26_iam_grant_access_three_bigquery_roles.PNG)

27. **Task 5 Checkpoint Verified:** Validated **Grant Dataform access to BigQuery** (*Assessment Completed!*, Score: 40 / 80).
    ![Task 5 Checkpoint Verified](screenshots/27_task5_checkpoint_verified.PNG)

---

### Executing the Workflow & Inspecting Logs (Task 6)

28. **Returning to Dataform:** Navigated back from IAM to **BigQuery > Dataform**.
    ![GCP Navigation Return Dataform](screenshots/28_gcp_navigation_return_dataform.PNG)

29. **Repository List After IAM Update:** Verified `quickstart-repository` in `us-central1` after IAM policy update notification.
    ![Dataform Repositories List Task 6](screenshots/29_dataform_repositories_list_task6.PNG)

30. **Opening Development Workspace:** Opened `quickstart-workspace` inside `quickstart-repository`.
    ![Dataform Repository Open Workspace Task 6](screenshots/30_dataform_repository_open_workspace_task6.PNG)

31. **Opening Execution Menu:** Clicked **Start execution** and selected **Execute actions**.
    ![Dataform Workspace Start Execution Menu](screenshots/31_dataform_workspace_start_execution_menu.PNG)

32. **Selecting All Actions:** Selected user credentials authentication, checked **All 4 selected** in *Select actions to execute*, and clicked **OK**.
    ![Dataform Execute Select All Actions](screenshots/32_dataform_execute_select_all_actions.PNG)

33. **Starting Workflow Execution:** Confirmed the 4 selected actions (`first_view`, `quickstart-source`, `quickstart-table`, `second_view`) and clicked **Start execution**.
    ![Dataform Execute Confirm Start](screenshots/33_dataform_execute_confirm_start.PNG)

34. **Task 6 Checkpoint Verified:** Validated **Create and execute the SQL workflow** (*Assessment Completed!*, Score: 80 / 80).
    ![Task 6 Checkpoint Verified](screenshots/34_task6_checkpoint_verified.PNG)

35. **Execution Log Succeeded:** Opened **Executions** and confirmed the workflow succeeded (`Dec 1, 2026, 8:24:41PM`, `10 seconds`, `4 actions`).
    ![Dataform Executions Log Success](screenshots/35_dataform_executions_log_success.PNG)

36. **Lab Completion:** Finished the lab with **Score: 80 / 80** and clicked **End**.
    ![Lab Completed Score 80 End](screenshots/36_lab_completed_score_80_end.PNG)
