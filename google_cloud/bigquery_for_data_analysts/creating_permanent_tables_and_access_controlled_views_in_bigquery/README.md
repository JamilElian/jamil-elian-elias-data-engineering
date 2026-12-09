# Creating Permanent Tables and Access-Controlled Views in BigQuery

## Overview

This lab covers creating permanent reporting tables and logical views using Standard SQL Data Definition Language (**DDL**) in **Google BigQuery** (`ID: GSP410`) over Google Analytics ecommerce session data (`data-to-insights.ecommerce.all_sessions_raw`). It walks through creating the `ecommerce` dataset in project `qwiklabs-gcp-01-e440cdbc2a52`, diagnosing `CREATE OR REPLACE TABLE` schema and positional matching rules, materializing deduplicated revenue transactions (`revenue_transactions_20170801`, `97` rows), creating labeled logical views (`vw_latest_transactions` and `vw_large_transactions`), aggregating product lists with `STRING_AGG`, restricting view results by session domain using `SESSION_USER()` and `REGEXP_EXTRACT`, and setting a `90`-day `expiration_timestamp`, finishing with **Score: 100 / 100**.

---

## Lab Objectives

- Create a new `ecommerce` dataset in project `qwiklabs-gcp-01-e440cdbc2a52` using the BigQuery console.
- Diagnose and fix `CREATE OR REPLACE TABLE` statements violating duplicate column names, column count mismatches, positional column mapping, and `NOT NULL` constraints on nullable revenue fields.
- Create the permanent `ecommerce.revenue_transactions_20170801` table with `CAST(visitId AS STRING)`, revenue scaled by `1,000,000`, `SELECT DISTINCT`, and explicit column descriptions (`97` transactions).
- Create and update logical views (`vw_latest_transactions` and `vw_large_transactions`) with `OPTIONS` (`description`, `labels`, and `expiration_timestamp`), `STRING_AGG`, and `SESSION_USER()` / `REGEXP_EXTRACT` domain filtering.

---

## BigQuery DDL Tables & Access-Controlled Views Architecture

```text
┌───────────────────────────────────────────────────────────┐
│        Source Table: data-to-insights.ecommerce           │
│                     all_sessions_raw                      │
└─────────────────────────────┬─────────────────────────────┘
                              │ Standard SQL DDL & Queries
                              ▼
┌───────────────────────────────────────────────────────────┐
│          Lab Project: qwiklabs-gcp-01-e440cdbc2a52       │
│  Dataset: ecommerce                                       │
│    ├── all_sessions_raw_20170801 (Permanent Table)        │
│    ├── revenue_transactions_20170801 (97 rows, REQUIRED)  │
│    ├── vw_latest_transactions (Logical View + Labels)     │
│    └── vw_large_transactions (STRING_AGG + SESSION_USER   │
│        domain filter + 90-day expiration_timestamp)       │
└───────────────────────────────────────────────────────────┘
```

### Lab Resources & Configuration Summary

| Component | Resource Identifier | Configuration / Details |
| :--- | :--- | :--- |
| **Lab Project** | `qwiklabs-gcp-01-e440cdbc2a52` | Student account `student-01-c99b7934b99d@qwiklabs.net`, completed with **Score: 100 / 100** |
| **Target Dataset** | `ecommerce` | Created in project `qwiklabs-gcp-01-e440cdbc2a52` |
| **Permanent Tables** | `all_sessions_raw_20170801`, `revenue_transactions_20170801` | `revenue_transactions_20170801` stores `97` deduplicated `20170801` revenue transactions (`FLOAT64` divided by `1,000,000`) |
| **Logical Views** | `vw_latest_transactions`, `vw_large_transactions` | Configured with `OPTIONS` (`description`, `labels`), `STRING_AGG`, `SESSION_USER()` domain filter (`qwiklabs.net`), and `90`-day `expiration_timestamp` |

---

## Directory Structure

```text
creating_permanent_tables_and_access_controlled_views_in_bigquery/
├── screenshots/                            # 45 step-by-step execution screenshots (.PNG)
├── src/
│   ├── create_tables_ddl.sql               # DDL queries 1–6 and revenue_transactions_20170801 creation
│   └── create_views_and_access_control.sql # Logical views, STRING_AGG, SESSION_USER() and expiration options
└── README.md                               # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/create_tables_ddl.sql`

```sql
-- Query 1 (Error expected): Duplicate column name 'fullVisitorId' in SELECT list
#standardSQL
CREATE OR REPLACE TABLE ecommerce.all_sessions_raw_20170801
OPTIONS(
  description="Raw data from analyst team into our dataset for 08/01/2017"
) AS
SELECT fullVisitorId, *
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE date = '20170801';

-- Query 2 (Error expected): Schema column count (2) does not match SELECT * count
#standardSQL
CREATE OR REPLACE TABLE ecommerce.all_sessions_raw_20170801
(
  fullVisitorId STRING OPTIONS(description="Unique visitor ID"),
  channelGrouping STRING OPTIONS(description="Channel e.g. Direct, Organic, Referral...")
)
OPTIONS(
  description="Raw data from analyst team into our dataset for 08/01/2017"
) AS
SELECT *
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE date = '20170801';

-- Query 3 (Valid syntax, positional mismatch warning): 'city' maps to 'channelGrouping' by position
#standardSQL
CREATE OR REPLACE TABLE ecommerce.all_sessions_raw_20170801
(
  fullVisitorId STRING OPTIONS(description="Unique visitor ID"),
  channelGrouping STRING OPTIONS(description="Channel e.g. Direct, Organic, Referral...")
)
OPTIONS(
  description="Raw data from analyst team into our dataset for 08/01/2017"
) AS
SELECT fullVisitorId, city
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE date = '20170801';

-- Query 4 (Error expected): totalTransactionRevenue contains NULLs but is marked NOT NULL
#standardSQL
CREATE OR REPLACE TABLE ecommerce.all_sessions_raw_20170801
(
  fullVisitorId STRING NOT NULL OPTIONS(description="Unique visitor ID"),
  channelGrouping STRING NOT NULL OPTIONS(description="Channel e.g. Direct, Organic, Referral..."),
  totalTransactionRevenue INT64 NOT NULL OPTIONS(description="Revenue * 10^6 for the transaction")
)
OPTIONS(
  description="Raw data from analyst team into our dataset for 08/01/2017"
) AS
SELECT fullVisitorId, channelGrouping, totalTransactionRevenue
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE date = '20170801';

-- Query 5 (Fixed): totalTransactionRevenue allows NULLs
#standardSQL
CREATE OR REPLACE TABLE ecommerce.all_sessions_raw_20170801
(
  fullVisitorId STRING NOT NULL OPTIONS(description="Unique visitor ID"),
  channelGrouping STRING NOT NULL OPTIONS(description="Channel e.g. Direct, Organic, Referral..."),
  totalTransactionRevenue INT64 OPTIONS(description="Revenue * 10^6 for the transaction")
)
OPTIONS(
  description="Raw data from analyst team into our dataset for 08/01/2017"
) AS
SELECT fullVisitorId, channelGrouping, totalTransactionRevenue
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE date = '20170801';

-- Query 6: Permanent revenue transactions table for 20170801 (97 deduplicated transactions)
#standardSQL
CREATE OR REPLACE TABLE ecommerce.revenue_transactions_20170801
(
  fullVisitorId STRING NOT NULL OPTIONS(description="Unique visitor ID"),
  visitId STRING NOT NULL OPTIONS(description="ID of the session, not unique across all users"),
  channelGrouping STRING NOT NULL OPTIONS(description="Channel e.g. Direct, Organic, Referral..."),
  totalTransactionRevenue FLOAT64 NOT NULL OPTIONS(description="Revenue for the transaction")
)
OPTIONS(
  description="Revenue transactions for 08/01/2017"
) AS
SELECT DISTINCT
  fullVisitorId,
  CAST(visitId AS STRING) AS visitId,
  channelGrouping,
  totalTransactionRevenue / 1000000 AS totalTransactionRevenue
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE date = '20170801'
  AND totalTransactionRevenue IS NOT NULL;
```

### `src/create_views_and_access_control.sql`

```sql
-- 1. Query latest 100 transactions with revenue
#standardSQL
SELECT DISTINCT
  date,
  fullVisitorId,
  CAST(visitId AS STRING) AS visitId,
  channelGrouping,
  totalTransactionRevenue / 1000000 AS totalTransactionRevenue
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE totalTransactionRevenue IS NOT NULL
ORDER BY date DESC
LIMIT 100;

-- 2. Create and label logical view vw_latest_transactions
#standardSQL
CREATE OR REPLACE VIEW ecommerce.vw_latest_transactions
OPTIONS(
  description="latest 100 ecommerce transactions",
  labels=[('report_type','operational')]
)
AS
SELECT DISTINCT
  date,
  fullVisitorId,
  CAST(visitId AS STRING) AS visitId,
  channelGrouping,
  totalTransactionRevenue / 1000000 AS totalTransactionRevenue
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE totalTransactionRevenue IS NOT NULL
ORDER BY date DESC
LIMIT 100;

-- 3. Create view vw_large_transactions for orders >= $1,000 in USD
#standardSQL
CREATE OR REPLACE VIEW ecommerce.vw_large_transactions
OPTIONS(
  description="large transactions for review",
  labels=[('org_unit','loss_prevention')]
)
AS
SELECT DISTINCT
  date,
  fullVisitorId,
  visitId,
  channelGrouping,
  totalTransactionRevenue / 1000000 AS revenue,
  currencyCode
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE (totalTransactionRevenue / 1000000) > 1000
  AND currencyCode = 'USD'
ORDER BY date DESC
LIMIT 10;

-- 4. Extra credit: Aggregate up to 10 product names per order using STRING_AGG
#standardSQL
CREATE OR REPLACE VIEW ecommerce.vw_large_transactions
OPTIONS(
  description="large transactions for review",
  labels=[('org_unit','loss_prevention')]
)
AS
SELECT DISTINCT
  date,
  fullVisitorId,
  visitId,
  channelGrouping,
  totalTransactionRevenue / 1000000 AS totalTransactionRevenue,
  currencyCode,
  STRING_AGG(DISTINCT v2ProductName ORDER BY v2ProductName LIMIT 10) AS products_ordered
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE (totalTransactionRevenue / 1000000) > 1000
  AND currencyCode = 'USD'
GROUP BY 1, 2, 3, 4, 5, 6
ORDER BY date DESC
LIMIT 10;

-- 5. Check current session user identity
#standardSQL
SELECT
  SESSION_USER() AS viewer_ldap;

-- 6. Restrict view access to qwiklabs.net domain and set 90-day expiration
#standardSQL
CREATE OR REPLACE VIEW ecommerce.vw_large_transactions
OPTIONS(
  description="large transactions for review",
  labels=[('org_unit','loss_prevention')],
  expiration_timestamp=TIMESTAMP_ADD(CURRENT_TIMESTAMP(), INTERVAL 90 DAY)
)
AS
SELECT DISTINCT
  SESSION_USER() AS viewer_ldap,
  REGEXP_EXTRACT(SESSION_USER(), r'@(.+)') AS domain,
  date,
  fullVisitorId,
  visitId,
  channelGrouping,
  totalTransactionRevenue / 1000000 AS totalTransactionRevenue,
  currencyCode,
  STRING_AGG(DISTINCT v2ProductName ORDER BY v2ProductName LIMIT 10) AS products_ordered
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE (totalTransactionRevenue / 1000000) > 1000
  AND currencyCode = 'USD'
  AND REGEXP_EXTRACT(SESSION_USER(), r'@(.+)') IN ('qwiklabs.net')
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8
ORDER BY date DESC
LIMIT 10;

-- 7. Verify view output
#standardSQL
SELECT *
FROM ecommerce.vw_large_transactions;
```

---

## Step-by-Step Execution & Verification Evidence

### Dataset Creation & Troubleshooting `CREATE TABLE` Statements (Tasks 1 & 2)

1. **Lab Initialization (`ID: GSP410`):** Started **Creating Permanent Tables and Access-Controlled Views in BigQuery** and retrieved temporary credentials (`student-01-c99b7934b99d@qwiklabs.net`, `Project ID: qwiklabs-gcp-01-e440cdbc2a52`).
   ![Lab Overview and Credentials](screenshots/01_lab_overview_gsp410_credentials.PNG)

2. **Navigating to BigQuery:** Opened the Google Cloud navigation menu and selected **BigQuery**.
   ![GCP Navigation Menu BigQuery](screenshots/02_gcp_nav_menu_bigquery_selected.PNG)

3. **Opening Dataset Creation Menu:** Selected **Create dataset** from the action menu on project `qwiklabs-gcp-01-e440cdbc2a52`.
   ![BigQuery Explorer Create Dataset Option](screenshots/03_bq_explorer_create_dataset_option.PNG)

4. **Creating `ecommerce` Dataset:** Entered `ecommerce` as **Dataset ID** and clicked **Create dataset**.
   ![BigQuery Create Dataset Dialog](screenshots/04_bq_create_dataset_ecommerce_dialog.PNG)

5. **Task 1 Checkpoint Verified:** Completed **Create a new dataset to store the tables** (*Assessment Completed!*).
   ![Task 1 Dataset Created Verified](screenshots/05_task1_dataset_created_verified.PNG)

6. **Query 1 — Duplicate Column Error:** Executed `SELECT fullVisitorId, *` in `CREATE OR REPLACE TABLE ecommerce.all_sessions_raw_20170801` and observed `CREATE TABLE has columns with duplicate name fullVisitorId at [8:2]`.
   ![Query 1 Duplicate Column Error](screenshots/06_bq_query1_duplicate_column_error.PNG)

7. **Query 1 — Rule Violation Note:** Noted that the statement violates the rule prohibiting duplicate column names.
   ![Query 1 Rule Violated Note](screenshots/07_q1_rule_violated_duplicate_columns.PNG)

8. **Query 1 — Rule #5 Verified:** Confirmed **Rule #5 duplicate column names are not allowed**.
   ![Quiz Query 1 Rule 5](screenshots/08_quiz_q1_rule5_duplicate_columns.PNG)

9. **Query 2 — Column Count Mismatch Error:** Ran `CREATE OR REPLACE TABLE` with a 2-column schema list (`fullVisitorId`, `channelGrouping`) and `SELECT *`, triggering the column count mismatch error at `[6:1]`.
   ![Query 2 Column Count Mismatch](screenshots/09_bq_query2_column_count_mismatch.PNG)

10. **Query 2 — Rule Violation Note:** Documented why the schema column count and `SELECT` column count must match.
    ![Query 2 Rule Violated Note](screenshots/10_q2_rule_violated_column_mismatch.PNG)

11. **Query 2 — Rule #2 Verified:** Confirmed **Rule #2 the query statement names are ignored** when matching columns by position.
    ![Quiz Query 2 Rule 2](screenshots/11_quiz_q2_rule2_column_names_ignored.PNG)

12. **Query 3 — Positional Mismatch Executed:** Executed the valid query selecting `fullVisitorId, city` into a schema defining `fullVisitorId` and `channelGrouping`, creating `all_sessions_raw_20170801`.
    ![Query 3 Table Created](screenshots/12_bq_query3_table_created_positional_mismatch.PNG)

13. **Query 3 — Positional Risk Verified:** Confirmed the risk that `city` values populate `channelGrouping` due to positional mapping.
    ![Quiz Query 3 Positional Mismatch](screenshots/13_quiz_q3_positional_column_mismatch.PNG)

14. **Task 2 Checkpoint — `Create a table` Verified:** Completed the objective check (*Assessment Completed!*).
    ![Task 2 Create Table Progress Verified](screenshots/14_task2_create_table_progress_verified.PNG)

15. **Query 4 — `NOT NULL` Constraint Error:** Ran Query 4 with `totalTransactionRevenue INT64 NOT NULL` and hit `Required field totalTransactionRevenue cannot be null`.
    ![Query 4 NOT NULL Revenue Error](screenshots/15_bq_query4_not_null_revenue_error.PNG)

16. **Query 4 — Nullable Fix Verified:** Confirmed `totalTransactionRevenue` must be nullable because not every visitor completes a purchase.
    ![Quiz Query 4 Nullable Fix](screenshots/16_quiz_q4_nullable_revenue_required.PNG)

17. **Query 5 — Table Replaced Successfully:** Removed `NOT NULL` from `totalTransactionRevenue` and replaced `all_sessions_raw_20170801` cleanly.
    ![Query 5 Table Replaced Success](screenshots/17_bq_query5_table_replaced_success.PNG)

18. **Inspecting `ecommerce` Dataset Tables:** Verified `all_sessions_raw_20170801` in the `ecommerce` dataset table list (`all_sessions_raw_ (1)` in Explorer).
    ![Ecommerce Dataset Tables](screenshots/18_bq_dataset_ecommerce_all_sessions_raw_table.PNG)

19. **Formal Schema Benefits Verified:** Confirmed all four benefits of formally defining a table schema in BigQuery.
    ![Quiz Schema Benefits](screenshots/19_quiz_q5_schema_benefits_all_checked.PNG)

20. **Task 2 Checkpoint — `Working as intended` Verified:** Completed the objective check (*Assessment Completed!*).
    ![Task 2 Working As Intended Verified](screenshots/20_task2_working_as_intended_verified.PNG)

---

### Permanent Revenue Table (`revenue_transactions_20170801`)

21. **Creating `revenue_transactions_20170801`:** Executed `CREATE OR REPLACE TABLE ecommerce.revenue_transactions_20170801` using `SELECT DISTINCT`, `CAST(visitId AS STRING)`, and `totalTransactionRevenue / 1000000` for `date = '20170801'` and `totalTransactionRevenue IS NOT NULL`.
    ![Revenue Transactions Table Created](screenshots/21_bq_revenue_transactions_table_created.PNG)

22. **Verifying Schema & Descriptions:** Inspected the **Schema** tab of `revenue_transactions_20170801` confirming `fullVisitorId`, `visitId`, `channelGrouping`, and `totalTransactionRevenue` types, modes, and descriptions.
    ![Revenue Transactions Schema Tab](screenshots/22_bq_revenue_transactions_schema_tab.PNG)

23. **Querying Row Count (`97` Rows):** Queried `totalTransactionRevenue` from `revenue_transactions_20170801`, confirming `1 - 50 of 97` rows.
    ![Revenue Transactions Query 97 Rows](screenshots/23_bq_revenue_transactions_query_97_rows.PNG)

24. **Transaction Count Question Verified:** Confirmed `97 transactions` returned.
    ![Quiz 97 Transactions](screenshots/24_quiz_q6_97_transactions_output.PNG)

25. **Upstream Table Updates Question Verified:** Confirmed permanent tables do not automatically reflect subsequent changes to upstream tables.
    ![Quiz Upstream Changes Not Reflected](screenshots/25_quiz_q7_upstream_changes_not_reflected.PNG)

26. **Task 2 Final Progress Verified:** Completed the *Create a table* check (*Assessment Completed!*).
    ![Task 2 Create Table Final Verified](screenshots/26_task2_create_table_final_verified.PNG)

---

### Creating Logical Views & Access Control (`Task 3` & `Extra Credit`)

27. **Querying Latest 100 Transactions:** Ran the ordered query across `data-to-insights.ecommerce.all_sessions_raw` (`ORDER BY date DESC LIMIT 100`), showing `2934.61` in the top row.
    ![Latest Transactions Query Results](screenshots/27_bq_latest_transactions_query_results.PNG)

28. **Latest Transaction Above `$2,000`:** Recorded `20170801` as the date of the latest transaction above `$2,000`.
    ![Latest Transaction Over 2000](screenshots/28_q8_latest_transaction_over_2000_answer.PNG)

29. **Creating `vw_latest_transactions`:** Created logical view `ecommerce.vw_latest_transactions` (`0 B` processed).
    ![View vw_latest_transactions Created](screenshots/29_bq_view_vw_latest_transactions_created.PNG)

30. **Updating `vw_latest_transactions` with `OPTIONS`:** Replaced `vw_latest_transactions` adding `description="latest 100 ecommerce transactions"` and `labels=[('report_type','operational')]`.
    ![View vw_latest_transactions Replaced](screenshots/30_bq_view_vw_latest_transactions_replaced_options.PNG)

31. **Inspecting View `Details` Tab:** Confirmed **Description** (`latest 100 ecommerce transactions`), **Labels** (`report_type : operational`), and the underlying SQL definition on the **Details** tab.
    ![View vw_latest_transactions Details](screenshots/31_bq_vw_latest_transactions_details_options.PNG)

32. **`CREATE VIEW` Duplicate Name Error:** Ran `CREATE VIEW` (without `OR REPLACE`) on `vw_latest_transactions` and observed `Already Exists: Table qwiklabs-gcp-01-e440cdbc2a52:ecommerce.vw_latest_transactions`.
    ![Create View Already Exists Error](screenshots/32_bq_create_view_already_exists_error.PNG)

33. **`CREATE VIEW IF NOT EXISTS` Verified:** Confirmed `CREATE VIEW IF NOT EXISTS` avoids an error when the view already exists by skipping creation.
    ![Quiz Create View IF NOT EXISTS](screenshots/33_quiz_create_view_if_not_exists.PNG)

34. **Creating `vw_large_transactions`:** Created `ecommerce.vw_large_transactions` with `description="large transactions for review"` and `labels=[('org_unit','loss_prevention')]`.
    ![View vw_large_transactions Created](screenshots/34_bq_vw_large_transactions_created.PNG)

35. **Querying `vw_large_transactions`:** Inspected the schema and queried `vw_large_transactions`, seeing `$1002.78` for `fullVisitorId` `8945917216741229076` on `20170801`.
    ![View vw_large_transactions Query Results](screenshots/35_bq_vw_large_transactions_query_results.PNG)

36. **Most Recent Order Over `$1,000` Verified:** Confirmed `$1002.78 for fullVisitorId 8945917216741229076`.
    ![Quiz Most Recent Order Over 1000](screenshots/36_quiz_most_recent_order_over_1000.PNG)

37. **Task 3 Checkpoint Verified:** Completed *Create a new view to returns recent 10 transactions* (*Assessment Completed!*).
    ![Task 3 View Verified](screenshots/37_task3_create_view_10_transactions_verified.PNG)

38. **Adding `STRING_AGG` (`products_ordered`):** Replaced `vw_large_transactions` using `STRING_AGG(DISTINCT v2ProductName ORDER BY v2ProductName LIMIT 10) AS products_ordered` and `GROUP BY 1,2,3,4,5,6`.
    ![View STRING_AGG Replaced](screenshots/38_bq_vw_large_transactions_string_agg.PNG)

39. **Verifying `products_ordered` in Schema:** Confirmed `products_ordered` (`STRING`, `NULLABLE`) appears in the view schema.
    ![View Schema With products_ordered](screenshots/39_bq_vw_large_transactions_schema_products_ordered.PNG)

40. **Checking `SESSION_USER()`:** Executed `SELECT SESSION_USER() AS viewer_ldap`, returning `student-01-c99b7934b99d@qwiklabs.net`.
    ![Session User Query Result](screenshots/40_bq_session_user_query_result.PNG)

41. **Filtering by Session Domain (`qwiklabs.net`):** Tested `REGEXP_EXTRACT(SESSION_USER(), r'@(.+)') IN ('qwiklabs.net')` in the query and confirmed `viewer_ldap` and `domain` (`qwiklabs.net`) in the results.
    ![Session User Domain Filter Results](screenshots/41_bq_session_user_domain_filter_results.PNG)

42. **Updating View with Domain Filter & `90`-Day Expiration:** Replaced `vw_large_transactions` with the `qwiklabs.net` domain filter and `expiration_timestamp=TIMESTAMP_ADD(CURRENT_TIMESTAMP(), INTERVAL 90 DAY)`.
    ![View Expiration 90 Days Replaced](screenshots/42_bq_vw_large_transactions_expiration_90d.PNG)

43. **Task 4 Checkpoint Verified:** Completed *Run a query with session_user in views for limiting data access* (*Assessment Completed!*).
    ![Task 4 Session User View Verified](screenshots/43_task4_session_user_view_verified.PNG)

44. **Selecting from `vw_large_transactions`:** Ran `SELECT * FROM ecommerce.vw_large_transactions` and verified rows are returned for the `qwiklabs.net` session.
    ![Select From vw_large_transactions](screenshots/44_bq_select_vw_large_transactions_verified.PNG)

45. **Lab Completed (`Score: 100 / 100`):** Finished **Creating Permanent Tables and Access-Controlled Views in BigQuery** (`ID: GSP410`) with **Score: 100 / 100**.
    ![Lab GSP410 Completed Score 100](screenshots/45_lab_gsp410_completed_score_100.PNG)
