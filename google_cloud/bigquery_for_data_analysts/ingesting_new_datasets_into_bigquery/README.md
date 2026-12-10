# Ingesting New Datasets into BigQuery

## Overview

This lab covers creating a dataset in BigQuery and ingesting data from multiple sources—a local CSV upload, a Google Cloud Storage bucket (`spls/gsp411/exports/products.csv`), and an external Google Spreadsheet (`products_comments`)—within project `qwiklabs-gcp-02-4a17a88b554f` (`ID: GSP411`). It also walks through handling table overwrite conflicts, querying inventory and restocking lead-time ratios in SQL, and updating a linked Google Sheet with live query visibility in BigQuery.

---

## Lab Objectives

- Create the `ecommerce` dataset in BigQuery under project `qwiklabs-gcp-02-4a17a88b554f`.
- Upload a local `products.csv` file into `ecommerce.products` (`1,090` rows) with schema auto-detection and inspect table details, preview rows, and top `stockLevel` items (`22 oz Water Bottle` with `19,678` units).
- Ingest `spls/gsp411/exports/products.csv` from Cloud Storage into `ecommerce.products`, diagnose the `Already Exists` error, and repeat the load job with **Write preference: Overwrite table**.
- Query products with `orderedQuantity > 0` and `SAFE_DIVIDE(orderedQuantity, stockLevel) >= .8` ordered by `restockingLeadTime DESC` (`Cam Indoor Security Camera - USA`, `42` days, `~81.8%` stock ratio).
- Export query results to Google Sheets, add a `comments` column, create external table `ecommerce.products_comments` (`Header rows to skip: 1`), and verify live updates in SQL queries.

---

## Ingestion & External Query Architecture

```text
┌───────────────────────────────────────────────────────────┐
│  Local CSV (products.csv) ──► Native Table:               │
│  ecommerce.products (1,090 rows, Overwrite via GCS)       │
└─────────────────────────────┬─────────────────────────────┘
                              │ SQL Restocking Query (>= 80%)
                              ▼
┌───────────────────────────────────────────────────────────┐
│   Query Results ──► Save results: Google Sheets           │
│   Added column: `comments` (live edits in Spreadsheet)    │
└─────────────────────────────┬─────────────────────────────┘
                              │ Drive External Table (skip 1 header)
                              ▼
┌───────────────────────────────────────────────────────────┐
│   External Table: ecommerce.products_comments             │
│   Queried live via SQL (`WHERE comments IS NOT NULL`)     │
└───────────────────────────────────────────────────────────┘
```

### Lab Summary & Key Findings

| Area | Identifier / Details | Key Outcome / Findings |
| :--- | :--- | :--- |
| **Lab & Project** | `GSP411`, project `qwiklabs-gcp-02-4a17a88b554f` | Student account `student-01-299b49f17e14@qwiklabs.net`, dataset `ecommerce` created |
| **CSV & GCS Ingestion** | `ecommerce.products` (`spls/gsp411/exports/products.csv`) | `1,090` rows; highest `stockLevel` is `22 oz Water Bottle` (`19,678`); overwriting existing table requires `Overwrite table` |
| **Restocking Need** | `orderedQuantity > 0` and `ratio >= .8` | `Cam Indoor Security Camera - USA` leads `restockingLeadTime` with `42` days and `0.81797...` (`~81%`) ratio |
| **External Sheets Table** | `ecommerce.products_comments` (Drive / Google Sheet) | Linked with `Header rows to skip: 1`; reflects live sheet edits (`new shipment on the way` and `more comments`) on re-query |

---

## Directory Structure

```text
ingesting_new_datasets_into_bigquery/
├── screenshots/                     # 42 step-by-step execution screenshots (.PNG)
├── src/
│   └── ingest_datasets_queries.sql  # SQL queries used across Tasks 2, 4, and 5
│   └── products.csv                 # products table in CSV format
└── README.md                        # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/ingest_datasets_queries.sql`

```sql
-- Task 2: Top 5 products by stockLevel in ecommerce.products (1,090 rows total)
#standardSQL
SELECT
  *
FROM
  ecommerce.products
ORDER BY
  stockLevel DESC
LIMIT 5;

-- Task 4: Products ordered (> 0), >= 80% through inventory, ordered by restockingLeadTime DESC
#standardSQL
SELECT
  *,
  SAFE_DIVIDE(orderedQuantity,stockLevel) AS ratio
FROM
  ecommerce.products
WHERE
# include products that have been ordered and
# are 80% through their inventory
orderedQuantity > 0
AND SAFE_DIVIDE(orderedQuantity,stockLevel) >= .8
ORDER BY
  restockingLeadTime DESC;

-- Task 5: Query external Google Sheets table ecommerce.products_comments
#standardSQL
SELECT * FROM ecommerce.products_comments WHERE comments IS NOT NULL;
```

---

## Step-by-Step Execution & Verification Evidence

### Task 1 & Task 2: Creating `ecommerce` Dataset and Ingesting CSV (`products`)

1. **Lab Initialization (`ID: GSP411`):** Opened **Ingesting New Datasets into BigQuery** (`Score: 0 / 100`) with credentials `student-01-299b49f17e14@qwiklabs.net` and project `qwiklabs-gcp-02-4a17a88b554f`.
   ![Lab Overview GSP411](screenshots/01_lab_overview_gsp411_credentials.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** on the student account welcome page.
   ![GCP Account Welcome Screen](screenshots/02_gcp_account_welcome_screen.PNG)

3. **Google Cloud Terms of Service:** Selected **Spain** and clicked **Agree and continue** for account `student 41f1127e`.
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service_dialog.PNG)

4. **Opening Create Dataset Menu:** Clicked the action menu next to project `qwiklabs-gcp-02-4a17a88...` in BigQuery Explorer and selected **Create dataset**.
   ![Create Dataset Menu](screenshots/04_bq_explorer_create_dataset_menu.PNG)

5. **Configuring `ecommerce` Dataset:** Set **Dataset ID** to `ecommerce` and highlighted **Create dataset**.
   ![Create Dataset Ecommerce Dialog](screenshots/05_bq_create_dataset_ecommerce_dialog.PNG)

6. **Task 1 Verified:** Completed **Create a new dataset to store tables** (*Assessment Completed!*).
   ![Task 1 Create Dataset Verified](screenshots/06_task1_create_dataset_verified.PNG)

7. **Opening `ecommerce` Dataset Actions:** Confirmed `ecommerce` was created and opened its action menu on **Open**.
   ![Dataset Ecommerce Actions Menu](screenshots/07_bq_explorer_ecommerce_actions_menu.PNG)

8. **Dataset Overview Create Table:** Clicked **+ Create Table** inside the `ecommerce` dataset view.
   ![Dataset Create Table Button](screenshots/08_bq_dataset_ecommerce_create_table_btn.PNG)

9. **Uploading Local `products.csv`:** Configured **Create table from: Upload**, selected `products.csv`, set format to **CSV**, destination table `products` in `ecommerce`, and checked **Auto detect**.
   ![Create Table CSV Upload](screenshots/09_bq_create_table_csv_upload_products.PNG)

10. **Inspecting `products` Table Details (`1,090` Rows):** Viewed the **Details** tab of `ecommerce.products`, confirming `Number of rows: 1,090`.
    ![Products Details 1090 Rows](screenshots/10_bq_products_details_1090_rows.PNG)

11. **Task 2 Verified:** Completed **Ingest a new dataset from a CSV** (*Assessment Completed!*).
    ![Task 2 Ingest CSV Verified](screenshots/11_task2_ingest_csv_verified.PNG)

12. **Reviewing Table Schema in Reference Panel:** Confirmed `1.09K rows` and fields `SKU`, `name`, `orderedQuantity`, `stockLevel`, and `restockingLeadTime`.
    ![Reference Products Schema](screenshots/12_bq_reference_products_schema_1090_rows.PNG)

13. **Row Count Question Verified:** Confirmed `1,090` rows in the table.
    ![Quiz Q1 1090 Rows](screenshots/13_quiz_q1_1090_rows_in_table.PNG)

14. **SQL Editor & Schema Reference:** Opened the query editor alongside the `products` schema reference.
    ![Query Editor Reference](screenshots/14_bq_query_editor_reference_products.PNG)

15. **Previewing `products` Rows:** Opened **Preview "products"** (`1 - 50 of 1090`) to inspect sample records.
    ![Preview Products 1090 Rows](screenshots/15_bq_preview_products_1090_rows.PNG)

16. **Top 5 Highest `stockLevel` Query:** Ran `ORDER BY stockLevel DESC LIMIT 5`, returning `22 oz Water Bottle` with `19678` units first.
    ![Top 5 StockLevel Query](screenshots/16_bq_query_top5_stocklevel_22oz_bottle.PNG)

17. **Inventory & SKU Options Questions Verified:** Confirmed `22 oz Water Bottle with 19,678 units` and that identical product names can map to different SKUs due to options like color or size.
    ![Quiz Q2 Q3 Highest Stock And SKU Options](screenshots/17_quiz_q2_q3_highest_stock_and_sku_options.PNG)

---

### Task 3: Ingesting Data from Cloud Storage & Overwrite Handling

18. **Opening Create Table from `ecommerce` Menu:** Selected **Create table** from the `ecommerce` dataset context menu.
    ![Explorer Ecommerce Create Table](screenshots/18_bq_explorer_ecommerce_create_table_menu.PNG)

19. **Configuring GCS Source (`spls/gsp411/exports/products.csv`):** Set source to **Google Cloud Storage**, URI `spls/gsp411/exports/products.csv`, format **CSV**, and destination `ecommerce.products`.
    ![Create Table From GCS](screenshots/19_bq_create_table_gcs_spls_gsp411_products.PNG)

20. **Encountering `Already Exists` Error:** Attempted to create `ecommerce.products` without overwrite enabled, triggering *Failed to create table: Already Exists*.
    ![Create Table Already Exists Error](screenshots/20_bq_create_table_already_exists_error.PNG)

21. **Error Cause Question Verified:** Confirmed the load failed because `ecommerce.products` already exists and overwrite was not specified.
    ![Quiz Q4 Already Exists Overwrite](screenshots/21_quiz_q4_already_exists_overwrite_option.PNG)

22. **Clicking `Go to job`:** Highlighted **Go to job** on the `Already Exists` notification banner.
    ![Error Banner Go To Job](screenshots/22_bq_create_table_error_go_to_job_btn.PNG)

23. **Repeating Load Job:** Opened **Load job details** and highlighted **Repeat load job**.
    ![Load Job Details Repeat Job](screenshots/23_bq_load_job_details_repeat_load_job.PNG)

24. **Setting `Overwrite table` in Advanced Options:** Selected **Overwrite table** under **Write preference** in **Advanced options** and clicked **Create table**.
    ![Advanced Options Overwrite Table](screenshots/24_bq_create_table_advanced_overwrite_table.PNG)

25. **Task 3 Verified:** Completed **Ingest data from Cloud Storage** (*Assessment Completed!*).
    ![Task 3 Ingest GCS Verified](screenshots/25_task3_ingest_gcs_verified.PNG)

26. **Verifying Top 5 Query After Overwrite:** Re-ran the `stockLevel DESC LIMIT 5` query against `ecommerce.products`.
    ![Top 5 Query After Overwrite](screenshots/26_bq_query_top5_stocklevel_after_overwrite.PNG)

---

### Task 4, Task 5 & Task 6: Restocking Ratio Query, Google Sheets & External Table

27. **Restocking Need & Turnover Ratio Query:** Executed the `SAFE_DIVIDE(orderedQuantity, stockLevel) >= .8` query sorted by `restockingLeadTime DESC`, showing `Cam Indoor Security Camera - ...` at `42` days and `0.817973231357...` ratio.
    ![Restocking Ratio Query Cam 42d](screenshots/27_bq_query_restocking_ratio_80pct_cam_42d.PNG)

28. **Restocking Question Verified:** Confirmed `Cam Indoor Security Camera - USA has 42 day restocking time and is 81% through existing stock levels.`.
    ![Quiz Q5 Cam 42 Days 81 Percent](screenshots/28_quiz_q5_cam_42_days_81_percent.PNG)

29. **Saving Query Results:** Highlighted **Save results** on the query output toolbar.
    ![Results Save Results Button](screenshots/29_bq_results_save_results_button.PNG)

30. **Selecting Google Sheets Export:** Chose **Google Sheets** from the **Save results** dropdown menu.
    ![Save Results Google Sheets](screenshots/30_bq_save_results_google_sheets_option.PNG)

31. **Opening Saved Spreadsheet:** Clicked **Open** on the *Saved to Sheets as "results-20261210-180402".* notification.
    ![Saved To Sheets Popup Open](screenshots/31_bq_saved_to_sheets_popup_open.PNG)

32. **Adding `comments` Column & Note:** Added `comments` in cell `G1`, entered `new shipment on the way` in `G2`, and highlighted **Share**.
    ![Sheets Comments Column New Shipment](screenshots/32_sheets_comments_column_new_shipment.PNG)

33. **Copying Spreadsheet Link:** Clicked **Copy link** inside the *Share "results-20261210-180402"* modal.
    ![Sheets Share Copy Link](screenshots/33_sheets_share_dialog_copy_link.PNG)

34. **Opening Create Table for External Sheet:** Selected **Create table** from the `ecommerce` dataset actions menu.
    ![Explorer Create External Table](screenshots/34_bq_explorer_ecommerce_create_external_table.PNG)

35. **Configuring External Table `products_comments`:** Set **Create table from: Drive**, pasted the Google Sheet URI, chose **Google Sheet**, and named the table `products_comments` (`External table`).
    ![Create External Table Products Comments](screenshots/35_bq_create_external_table_products_comments.PNG)

36. **Skipping Header Row (`1`):** Opened **Advanced options**, set **Header rows to skip** to `1`, and highlighted **Create table**.
    ![Create External Table Skip 1 Header](screenshots/36_bq_create_external_table_skip_1_header_row.PNG)

37. **Task 4 Verified:** Completed **Ingest a new dataset from a Google Spreadsheet** (*Assessment Completed!*).
    ![Task 4 Ingest Spreadsheet Verified](screenshots/37_task4_ingest_google_spreadsheet_verified.PNG)

38. **External Table in Explorer:** Confirmed `products_comments` appears under `ecommerce` in BigQuery Explorer.
    ![Products Comments Table Visible](screenshots/38_bq_explorer_products_comments_table_visible.PNG)

39. **Querying `products_comments` (`1` Row):** Ran `SELECT * FROM ecommerce.products_comments WHERE comments IS NOT NULL`, returning the `Cam Indoor Security Camera - U...` row with `new shipment on the way`.
    ![Query Products Comments 1 Row](screenshots/39_bq_query_products_comments_not_null_1_row.PNG)

40. **Adding a Second Comment in Sheets:** Added `more comments` in cell `G3` of `results-20261210-180402`.
    ![Sheets Add More Comments Row 3](screenshots/40_sheets_add_more_comments_row3.PNG)

41. **Confirming Live Update in BigQuery (`2` Rows):** Re-ran the `comments IS NOT NULL` query and saw both rows (`new shipment on the way` and `more comments`).
    ![Query Products Comments 2 Rows Updated](screenshots/41_bq_query_products_comments_2_rows_updated.PNG)

42. **External Table Preview Question Verified:** Confirmed preview is unavailable because the data lives in Google Spreadsheets rather than BigQuery storage.
    ![Quiz Q6 External Table Lives In Sheets](screenshots/42_quiz_q6_external_table_lives_in_sheets.PNG)
