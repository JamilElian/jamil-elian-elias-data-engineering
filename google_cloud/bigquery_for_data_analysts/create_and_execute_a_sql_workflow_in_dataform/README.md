# Create and execute a SQL workflow in Dataform

## Overview

This lab walks through creating and executing a SQL workflow in **Dataform** to materialize views and tables in **BigQuery**. Working in project `qwiklabs-gcp-00-9961cffa9026` with account `student-01-2f3b01559d92@qwiklabs.net`, the workflow provisions `quickstart-repository` in `europe-west4`, initializes `quickstart-workspace`, defines `definitions/quickstart-source.sqlx` (`view`) and `definitions/quickstart-table.sqlx` (`table` referencing `${ref("quickstart-source")}`), grants BigQuery IAM roles to the Dataform service account (`service-946104966889@gcp-sa-dataform.iam.gserviceaccount.com`), executes all workflow actions into the `dataform` dataset, and reviews execution logs, finishing with **Score: 80 / 80**.

---

## Lab Objectives

- Create a Dataform repository (`quickstart-repository`) in `europe-west4` and note the generated Dataform service account.
- Create and initialize development workspace `quickstart-workspace`.
- Author SQLX definitions for a source view (`definitions/quickstart-source.sqlx`) and an aggregated table (`definitions/quickstart-table.sqlx` using `${ref("quickstart-source")}`).
- Grant *BigQuery Job User*, *BigQuery Data Editor*, and *BigQuery Data Viewer* roles in IAM to the Dataform service account.
- Execute the workflow actions with student credentials and inspect execution details and logs in the **Executions** tab.

---

## Dataform Workflow Architecture

```text
┌────────────────────────────────────────────────────────────────┐
│                 Dataform Workspace: quickstart-workspace       │
│              Repository: quickstart-repository (europe-west4)  │
│                                                                │
│  ┌───────────────────────────────────────┐                     │
│  │ definitions/quickstart-source.sqlx    │  (type: "view")     │
│  │ UNION ALL: apples (2), oranges (5),   │                     │
│  │ pears (1), bananas (0)                │                     │
│  └───────────────────┬───────────────────┘                     │
│                      │ ${ref("quickstart-source")}             │
│                      ▼                                         │
│  ┌───────────────────────────────────────┐                     │
│  │ definitions/quickstart-table.sqlx     │  (type: "table")    │
│  │ SELECT fruit, SUM(count) AS count     │                     │
│  │ GROUP BY 1                            │                     │
│  └───────────────────┬───────────────────┘                     │
└──────────────────────┼─────────────────────────────────────────┘
                       │ IAM: BigQuery Job User, Data Editor,
                       │      Data Viewer (Dataform SA)
                       ▼
┌────────────────────────────────────────────────────────────────┐
│        BigQuery Dataset: qwiklabs-gcp-00-9961cffa9026.dataform │
│  ├── Views: quickstart-source, first_view, second_view       │
│  └── Table: quickstart-table (Executed in 10s, Success)      │
└────────────────────────────────────────────────────────────────┘
```

### Lab Summary & Configuration Details

| Area | Identifier / Details | Configuration / Outcome |
| :--- | :--- | :--- |
| **Repository & Workspace** | `quickstart-repository` (`europe-west4`), `quickstart-workspace` | Initialized in project `qwiklabs-gcp-00-9961cffa9026`, completed with **Score: 80 / 80** |
| **SQLX Definitions** | `definitions/quickstart-source.sqlx`, `definitions/quickstart-table.sqlx` | View with `UNION ALL` fruit rows; table aggregating `SUM(count)` via `${ref("quickstart-source")}` |
| **IAM Service Account** | `service-946104966889@gcp-sa-dataform.iam.gserviceaccount.com` | Granted *BigQuery Job User*, *BigQuery Data Editor*, and *BigQuery Data Viewer* |
| **Execution & Logs** | Dataset `dataform`, run `ada37f38-9785-40ed-8fec-2446a8583ff8` | Executed 4 actions in `10 seconds` (*Status: Success*) and verified in **Executions** |

---

## Source Code (`src/`)

### `src/definitions/quickstart-source.sqlx`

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

### `src/definitions/quickstart-table.sqlx`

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

---

## Directory Structure

```text
create_and_execute_a_sql_workflow_in_dataform/
├── screenshots/ # Step-by-step execution screenshots (.PNG)
├── src/
│   └── definitions/
│       ├── quickstart-source.sqlx
│       └── quickstart-table.sqlx
└── README.md    # Lab documentation, architecture diagram, SQLX code, and verification evidence
```

---

## Step-by-Step Execution & Verification Evidence

### Tasks 1 & 2: Creating Repository (`europe-west4`) and Initializing Workspace

1. **Lab Initialization:** Opened **Create and execute a SQL workflow in Dataform** (`Score: 0 / 80`) with credentials `student-01-2f3b01559d92@qwiklabs.net` and project ID `qwiklabs-gcp-00-9961cffa9026`.
   ![Lab Overview And Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** on the student account welcome page.
   ![Account Welcome Screen](screenshots/02_account_welcome_i_understand.PNG)

3. **Google Cloud Terms Acceptance:** Selected **Spain**, accepted the Terms of Service, and clicked **Agree and continue**.
   ![GCP Terms Acceptance](screenshots/03_gcp_welcome_spain_agree_continue.PNG)

4. **Navigating to Dataform:** Opened the navigation menu, selected **BigQuery**, and chose **Dataform**.
   ![Navigate To Dataform](screenshots/04_gcp_nav_bigquery_dataform_selected.PNG)

5. **Opening Create Repository Flow:** Clicked **+ Create repository** on the Dataform landing page.
   ![Create Repository Button](screenshots/05_dataform_create_repository_button.PNG)

6. **Configuring `quickstart-repository`:** Entered Repository ID `quickstart-repository`, selected Region `europe-west4 (Netherlands)`, and clicked **Create**.
   ![Configure Quickstart Repository](screenshots/06_dataform_create_repository_quickstart_europe_west4.PNG)

7. **Repository Created & Service Account Shown:** Confirmed repository creation and copied service account `service-946104966889@gcp-sa-dataform.iam.gserviceaccount.com` before clicking **Go to repositories**.
   ![Repository Created Service Account](screenshots/07_dataform_repository_created_service_account.PNG)

8. **Task 1 Checkpoint Verified:** Completed **Create a Dataform repository.** (*Assessment Completed!*).
   ![Task 1 Verified](screenshots/08_task1_create_repository_verified.PNG)

9. **Opening `quickstart-repository`:** Selected `quickstart-repository` (`europe-west4`) from the repositories table.
   ![Repositories List](screenshots/09_dataform_repositories_list_quickstart_repository.PNG)

10. **Creating a Development Workspace:** Clicked **+ Create development workspace** inside `quickstart-repository`.
    ![Create Development Workspace Button](screenshots/10_dataform_create_development_workspace_button.PNG)

11. **Entering Workspace ID:** Entered `quickstart-workspace` as Workspace ID and clicked **Create**.
    ![Create Workspace Quickstart](screenshots/11_dataform_create_workspace_quickstart_create.PNG)

12. **Workspace Created:** Located `quickstart-workspace` under **Development Workspaces**.
    ![Workspace Created](screenshots/12_dataform_workspace_created_quickstart_workspace.PNG)

13. **Initializing Workspace:** Opened `quickstart-workspace` and clicked **Initialize workspace**.
    ![Initialize Workspace Button](screenshots/13_dataform_workspace_initialize_workspace_button.PNG)

14. **Task 2 Checkpoint Verified:** Completed **Create a Dataform workspace.** (*Assessment Completed!*).
    ![Task 2 Verified](screenshots/14_task2_create_workspace_verified.PNG)

---

### Tasks 3 & 4: Authoring `quickstart-source.sqlx` and `quickstart-table.sqlx`

15. **Workspace Initialized:** Verified initial workspace files (`definitions/`, `includes/`, `first_view.sqlx`) and opened the menu next to `*definitions`.
    ![Workspace Initialized Definitions Menu](screenshots/15_dataform_workspace_initialized_definitions_menu.PNG)

16. **Selecting Create File:** Clicked **Create file** from the `*definitions` context menu.
    ![Definitions Context Menu Create File](screenshots/16_dataform_definitions_context_menu_create_file.PNG)

17. **Creating `definitions/quickstart-source.sqlx`:** Entered file path `definitions/quickstart-source.sqlx` and clicked **+ Create file**.
    ![Create Quickstart Source SQLX](screenshots/17_dataform_create_file_quickstart_source_sqlx.PNG)

18. **Writing Source View Definition:** Entered the `view` config block and `UNION ALL` fruit rows (`apples`, `oranges`, `pears`, `bananas`) in `definitions/quickstart-source.sqlx`.
    ![Quickstart Source Code Entered](screenshots/18_dataform_quickstart_source_sqlx_code_entered.PNG)

19. **Compiled Source View:** Verified `quickstart-source` compiled cleanly (*Type: View*) and opened the `*definitions` menu again.
    ![Quickstart Source Compiled](screenshots/19_dataform_quickstart_source_compiled_view.PNG)

20. **Opening Create File for Table:** Selected **Create file** from `*definitions` to create the table definition file.
    ![Definitions Menu Create File For Table](screenshots/20_dataform_definitions_menu_create_file_for_table.PNG)

21. **Creating `definitions/quickstart-table.sqlx`:** Entered file path `definitions/quickstart-table.sqlx` and clicked **+ Create file**.
    ![Create Quickstart Table SQLX](screenshots/21_dataform_create_file_quickstart_table_sqlx.PNG)

22. **Writing & Compiling Table Definition:** Added the `table` config block and `SELECT fruit, SUM(count) as count FROM ${ref("quickstart-source")} GROUP BY 1`, confirming compilation (*Type: Table*, dependency `dataform.quickstart-source`).
    ![Quickstart Table Compiled](screenshots/22_dataform_quickstart_table_sqlx_compiled.PNG)

---

### Task 5: Granting BigQuery IAM Roles to the Dataform Service Account

23. **Navigating to IAM:** Opened the navigation menu and selected **IAM & Admin > IAM**.
    ![Navigate To IAM](screenshots/23_gcp_nav_iam_admin_iam_selected.PNG)

24. **Opening Grant Access:** On **IAM** (*View by principals*), clicked **+ Grant access**.
    ![IAM View By Principals Grant Access](screenshots/24_iam_permissions_grant_access_button.PNG)

25. **Assigning BigQuery Roles:** Entered principal `service-946104966889@gcp-sa-dataform.iam.gserviceaccount.com`, added **BigQuery Job User**, **BigQuery Data Editor**, and **BigQuery Data Viewer**, and clicked **Save**.
    ![Grant Access Roles To Dataform SA](screenshots/25_iam_grant_access_dataform_sa_bigquery_roles.PNG)

26. **Task 3 Checkpoint Verified:** Completed **Grant Dataform access to BigQuery.** (*Assessment Completed!*).
    ![Task 3 Verified](screenshots/26_task3_grant_dataform_access_bigquery_verified.PNG)

27. **IAM Policy Updated:** Confirmed *Policy updated.* and navigated back via **BigQuery > Dataform**.
    ![Policy Updated Nav To Dataform](screenshots/27_iam_policy_updated_nav_to_dataform.PNG)

---

### Task 6: Executing the Workflow & Inspecting Execution Logs

28. **Returning to Dataform Repositories:** Selected `quickstart-repository` from the Dataform repositories list.
    ![Repositories List After IAM](screenshots/28_dataform_repositories_list_after_iam.PNG)

29. **Opening Development Workspace:** Selected `quickstart-workspace` under **Development Workspaces**.
    ![Workspaces List Quickstart Workspace](screenshots/29_dataform_workspaces_list_quickstart_workspace.PNG)

30. **Opening Execute Actions:** Clicked **Start execution** and selected **Execute actions**.
    ![Start Execution Execute Actions](screenshots/30_dataform_start_execution_execute_actions.PNG)

31. **Starting Execution with Student Credentials:** Confirmed execution with user credentials of `student-01-2f3b01559d92@qwiklabs.net` across the 4 actions (`first_view`, `quickstart-source`, `quickstart-table`, `second_view`) and clicked **Start execution**.
    ![Execute Actions Modal Start](screenshots/31_dataform_execute_actions_all_selected_start.PNG)

32. **Task 4 Checkpoint Verified:** Completed **Create and execute the SQL workflow.** (*Assessment completed!*).
    ![Task 4 Verified](screenshots/32_task4_create_execute_sql_workflow_verified.PNG)

33. **Viewing Executions Tab:** Opened **Executions** on `quickstart-workspace` and saw the completed run (`Dec 14, 2026, 7:14:28PM`, `10 seconds`, `4 actions`, compilation result `ada37f38-9785-40ed-8fec-2446a8583ff8`).
    ![Executions Tab Run Completed](screenshots/33_dataform_executions_tab_run_completed.PNG)

34. **Inspecting Execution Details & Actions:** Opened the run details (*Status: Success*, *Duration: 10 seconds*) and verified all 4 actions (`quickstart-source`, `first_view`, `second_view`, `quickstart-table`) in dataset `dataform`.
    ![Execution Details Success](screenshots/34_dataform_execution_details_success_actions.PNG)

35. **Lab Completed (`Score: 80 / 80`):** Completed **Create and execute a SQL workflow in Dataform** with **Score: 80 / 80**.
    ![Lab Completed Score 80](screenshots/35_lab_completed_score_80_end.PNG)
