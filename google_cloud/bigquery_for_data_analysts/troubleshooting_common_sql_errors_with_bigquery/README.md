# Troubleshooting Common SQL Errors with BigQuery

## Overview

This lab covers pinning external projects in the BigQuery Explorer and diagnosing and fixing Standard SQL syntax and logic errors using the BigQuery query editor, query validator, and results inspection over `data-to-insights.ecommerce.rev_transactions` (`ID: GSP408`). Working through real-world troubleshooting scenarios—empty `SELECT` lists, legacy SQL brackets vs. backticks, missing commas/aliases, `COUNT(DISTINCT ...)` with `GROUP BY`, ordering and `HAVING` vs. `WHERE` on aggregated aliases, and `COUNT(DISTINCT ...)` for distinct products by category—the lab finishes with **Score: 100 / 100**.

---

## Lab Objectives

- Pin the public `data-to-insights` project to the BigQuery Explorer tree via **+ Add data > Star a project by name**.
- Troubleshoot syntax and query-validation errors (`SELECT` list empty, legacy SQL `[...]` brackets, missing commas/aliases) when querying `data-to-insights.ecommerce.rev_transactions`.
- Aggregate unique checkout visitors (`19,981` for `Checkout Confirmation`) using `COUNT(DISTINCT fullVisitorId)` and `GROUP BY`.
- Analyze city-level transactions and distinct visitors (`Mountain View` leading known cities with `2,986` distinct visitors) and filter aggregated averages (`avg_products_ordered > 20`, returning `Jakarta`) using `HAVING` instead of `WHERE`.
- Count distinct products per category (`COUNT(DISTINCT hits_product_v2ProductName)` with `IS NOT NULL` and `LIMIT 5`, with `(not set)` highest at `387`).

---

## Troubleshooting & Query Logic Flow

```text
┌───────────────────────────────────────────────────────────┐
│        BigQuery Explorer (+ Add data > Star project)      │
│             Pinned Project: data-to-insights              │
└─────────────────────────────┬─────────────────────────────┘
                              │ Standard SQL Queries
                              ▼
┌───────────────────────────────────────────────────────────┐
│        Source Table: data-to-insights.ecommerce           │
│                     rev_transactions                      │
│  ├── Checkout Confirmation: 19,981 distinct visitors      │
│  ├── City aggregations & HAVING avg_products_ordered > 20 │
│  │   (Jakarta: ~36.29; Mountain View: 2,986 visitors)     │
│  └── Top 5 categories by distinct products                │
│      (COUNT(DISTINCT hits_product_v2ProductName))         │
└───────────────────────────────────────────────────────────┘
```

### Lab Summary & Key Findings

| Area | Identifier / Details | Key Outcome / Findings |
| :--- | :--- | :--- |
| **Lab & Project** | `GSP408`, project `qwiklabs-gcp-00-31fe455bf3cb` | Student account `student-01-271a51e669eb@qwiklabs.net`, completed with **Score: 100 / 100** |
| **Public Project** | `data-to-insights` | Starred in Explorer to browse and query `ecommerce.rev_transactions` |
| **Checkout Visitors** | `hits_page_pageTitle = "Checkout Confirmation"` | `19,981` unique visitors (`COUNT(DISTINCT fullVisitorId)`) |
| **City & Order Metrics** | `geoNetwork_city`, `totals_transactions` | `Mountain View` has `2,986` distinct visitors (ignoring unavailable data); `Jakarta` is the only city with `avg_products_ordered > 20` (`~36.29`) using `HAVING` |
| **Product Categories** | `hits_product_v2ProductName`, `hits_product_v2ProductCategory` | Using `COUNT(DISTINCT ...)` with `IS NOT NULL` and `LIMIT 5`, `(not set)` leads with `387` distinct products |

---

## Directory Structure

```text
troubleshooting_common_sql_errors_with_bigquery/
├── screenshots/                     # 41 step-by-step execution screenshots (.PNG)
├── src/
│   └── troubleshoot_sql_queries.sql # SQL queries used across Tasks 2–4
└── README.md                        # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/troubleshoot_sql_queries.sql`

```sql
-- Task 2.1: Broken example queries (for reference)
-- #standardSQL
-- SELECT  FROM `data-to-inghts.ecommerce.rev_transactions` LIMIT 1000;
-- #standardSQL
-- SELECT * FROM [data-to-insights:ecommerce.rev_transactions] LIMIT 1000;
-- #standardSQL
-- SELECT FROM `data-to-insights.ecommerce.rev_transactions`;

-- Task 2.2: Single column query
#standardSQL
SELECT
  fullVisitorId
FROM `data-to-insights.ecommerce.rev_transactions`;

-- Task 2.3: Missing comma (returns 1 column aliased as hits_page_pageTitle)
#standardSQL
SELECT
  fullVisitorId hits_page_pageTitle
FROM `data-to-insights.ecommerce.rev_transactions`
LIMIT 1000;

-- Task 2.4: Fixed comma with two columns
#standardSQL
SELECT
  fullVisitorId,
  hits_page_pageTitle
FROM `data-to-insights.ecommerce.rev_transactions`
LIMIT 1000;

-- Task 2.5: Unique visitors per page title using COUNT(DISTINCT) and GROUP BY
#standardSQL
SELECT
  COUNT(DISTINCT fullVisitorId) AS visitor_count,
  hits_page_pageTitle
FROM `data-to-insights.ecommerce.rev_transactions`
GROUP BY hits_page_pageTitle;

-- Task 2.6: Unique visitors who reached "Checkout Confirmation" (19,981)
#standardSQL
SELECT
  COUNT(DISTINCT fullVisitorId) AS visitor_count,
  hits_page_pageTitle
FROM `data-to-insights.ecommerce.rev_transactions`
WHERE hits_page_pageTitle = "Checkout Confirmation"
GROUP BY hits_page_pageTitle;

-- Task 3.1: Transactions and distinct visitors by city
#standardSQL
SELECT
  geoNetwork_city,
  SUM(totals_transactions) AS totals_transactions,
  COUNT(DISTINCT fullVisitorId) AS distinct_visitors
FROM `data-to-insights.ecommerce.rev_transactions`
GROUP BY geoNetwork_city;

-- Task 3.2: Order top cities by distinct visitors descending
#standardSQL
SELECT
  geoNetwork_city,
  SUM(totals_transactions) AS totals_transactions,
  COUNT(DISTINCT fullVisitorId) AS distinct_visitors
FROM `data-to-insights.ecommerce.rev_transactions`
GROUP BY geoNetwork_city
ORDER BY distinct_visitors DESC;

-- Task 3.3: Average products ordered per distinct visitor by city
#standardSQL
SELECT
  geoNetwork_city,
  SUM(totals_transactions) AS total_products_ordered,
  COUNT(DISTINCT fullVisitorId) AS distinct_visitors,
  SUM(totals_transactions) / COUNT(DISTINCT fullVisitorId) AS avg_products_ordered
FROM `data-to-insights.ecommerce.rev_transactions`
GROUP BY geoNetwork_city
ORDER BY avg_products_ordered DESC;

-- Task 3.4: Filter aggregated results with HAVING avg_products_ordered > 20
#standardSQL
SELECT
  geoNetwork_city,
  SUM(totals_transactions) AS total_products_ordered,
  COUNT(DISTINCT fullVisitorId) AS distinct_visitors,
  SUM(totals_transactions) / COUNT(DISTINCT fullVisitorId) AS avg_products_ordered
FROM `data-to-insights.ecommerce.rev_transactions`
GROUP BY geoNetwork_city
HAVING avg_products_ordered > 20
ORDER BY avg_products_ordered DESC;

-- Task 4.1: Product names and categories grouped by position
#standardSQL
SELECT
  hits_product_v2ProductName,
  hits_product_v2ProductCategory
FROM `data-to-insights.ecommerce.rev_transactions`
GROUP BY 1, 2;

-- Task 4.2: Non-distinct count of products by category (non-null product names)
#standardSQL
SELECT
  COUNT(hits_product_v2ProductName) AS number_of_products,
  hits_product_v2ProductCategory
FROM `data-to-insights.ecommerce.rev_transactions`
WHERE hits_product_v2ProductName IS NOT NULL
GROUP BY hits_product_v2ProductCategory
ORDER BY number_of_products DESC;

-- Task 4.3: Distinct products per category (top 5 categories)
#standardSQL
SELECT
  COUNT(DISTINCT hits_product_v2ProductName) AS number_of_products,
  hits_product_v2ProductCategory
FROM `data-to-insights.ecommerce.rev_transactions`
WHERE hits_product_v2ProductName IS NOT NULL
GROUP BY hits_product_v2ProductCategory
ORDER BY number_of_products DESC
LIMIT 5;
```

---

## Step-by-Step Execution & Verification Evidence

### Task 1: Pinning `data-to-insights` & Initial Syntax Errors

1. **Lab Initialization (`ID: GSP408`):** Started **Troubleshooting Common SQL Errors with BigQuery** and obtained temporary credentials (`student-01-271a51e669eb@qwiklabs.net`, project `qwiklabs-gcp-00-31fe455bf3cb`).
   ![Lab Overview and Credentials](screenshots/01_lab_overview_gsp408_credentials.PNG)

2. **Google Account Welcome Screen:** Accepted the student account notice by selecting **I understand**.
   ![GCP Account Welcome Screen](screenshots/02_gcp_account_welcome_screen.PNG)

3. **Google Cloud Terms of Service:** Selected **Spain** and clicked **Agree and continue**.
   ![GCP Terms of Service Dialog](screenshots/03_gcp_terms_of_service_dialog.PNG)

4. **Navigating to BigQuery:** Opened the Google Cloud console for `qwiklabs-gcp-00-31fe455bf3cb` and selected **BigQuery** in the navigation menu.
   ![GCP Dashboard BigQuery Nav Selected](screenshots/04_gcp_dashboard_bigquery_nav_selected.PNG)

5. **Closing BigQuery Welcome Modal:** Dismissed the **Welcome to BigQuery in the Cloud Console** dialog with **Done**.
   ![BigQuery Welcome Modal Done](screenshots/05_bq_welcome_modal_done_button.PNG)

6. **Opening `+ Add data`:** Clicked **+ Add data** in the BigQuery Explorer pane.
   ![BigQuery Explorer Add Data Button](screenshots/06_bq_explorer_add_data_button.PNG)

7. **Selecting `Star a project by name`:** Chose **Star a project by name** from the data source menu.
   ![BigQuery Add Data Star Project](screenshots/07_bq_add_data_star_project_by_name.PNG)

8. **Entering `data-to-insights`:** Typed `data-to-insights` in the **Star a project** modal and clicked **Star**.
   ![BigQuery Star Project Data To Insights](screenshots/08_bq_star_a_project_data_to_insights.PNG)

9. **Project Pinned in Explorer:** Confirmed `data-to-insights` appears in Explorer with the `'data-to-insights' was starred.` toast.
   ![BigQuery Explorer Data To Insights Starred](screenshots/09_bq_explorer_data_to_insights_starred.PNG)

10. **Empty `SELECT` List & Dataset Typo:** Ran `SELECT FROM `data-to-inghts.ecommerce.rev_transactions` LIMIT 1000`, resulting in `Syntax error: SELECT list must not be empty at [2:9]`.
    ![Query Empty Select Syntax Error](screenshots/10_bq_query_empty_select_syntax_error.PNG)

11. **Question 1 Verified:** Confirmed the query had no columns in `SELECT` and a typo in the dataset/project name.
    ![Quiz Q1 Empty Select And Dataset Typo](screenshots/11_quiz_q1_empty_select_and_dataset_typo.PNG)

12. **Legacy SQL Bracket Syntax Error:** Ran `SELECT * FROM [data-to-insights:ecommerce.rev_transactions] LIMIT 1000` under Standard SQL, triggering a syntax error on `[` at `[2:15]`.
    ![Query Legacy Brackets Syntax Error](screenshots/12_bq_query_legacy_brackets_syntax_error.PNG)

13. **Question 2 Verified:** Confirmed the query used legacy SQL bracket notation.
    ![Quiz Q2 Legacy SQL Syntax](screenshots/13_quiz_q2_legacy_sql_syntax.PNG)

14. **Standard SQL Empty `SELECT` Error:** Ran `SELECT FROM `data-to-insights.ecommerce.rev_transactions`` and saw `Syntax error: SELECT list must not be empty at [2:8]`.
    ![Query Standard SQL Empty Select Error](screenshots/14_bq_query_standard_sql_empty_select_error.PNG)

15. **Question 3 Verified:** Confirmed there were still no columns defined in `SELECT`.
    ![Quiz Q3 Still No Columns In Select](screenshots/15_quiz_q3_still_no_columns_in_select.PNG)

16. **Single Column `fullVisitorId` Query:** Ran `SELECT fullVisitorId FROM `data-to-insights.ecommerce.rev_transactions``, returning `1 - 50 of 56535` rows.
    ![Query FullVisitorId Only Results](screenshots/16_bq_query_fullvisitorid_only_results.PNG)

17. **Question 4 Verified:** Confirmed the page title column was missing and the query lacked aggregations, limits, or sorting to be insightful.
    ![Quiz Q4 Missing Page Title And Insights](screenshots/17_quiz_q4_missing_page_title_and_insights.PNG)

18. **Missing Comma Treated as Alias:** Ran `SELECT fullVisitorId hits_page_pageTitle ... LIMIT 1000`, returning `1` column aliased as `hits_page_pageTitle` (`1 - 50 of 1000` rows).
    ![Query Alias Without Comma 1 Column](screenshots/18_bq_query_alias_without_comma_1_column.PNG)

19. **Question 5 Verified:** Confirmed the query returns `1` column named `hits_page_pageTitle`.
    ![Quiz Q5 One Column Named Hits Page PageTitle](screenshots/19_quiz_q5_one_column_named_hits_page_pagetitle.PNG)

20. **Comma Added for Two Columns:** Fixed the comma between `fullVisitorId` and `hits_page_pageTitle`, displaying `Checkout Confirmation` rows (`1 - 50 of 1000`).
    ![Query Comma Fixed Checkout Confirmation](screenshots/20_bq_query_comma_fixed_checkout_confirmation.PNG)

---

### Task 2: Unique Checkout Visitors (`Checkout Confirmation`)

21. **Missing `GROUP BY` Error:** Ran `COUNT(fullVisitorId) AS visitor_count, hits_page_pageTitle` without `GROUP BY`, triggering an error at `[4:3]`.
    ![Query Count Without Group By Error](screenshots/21_bq_query_count_without_group_by_error.PNG)

22. **Question 6 Verified:** Confirmed a `GROUP BY` clause was missing and `COUNT()` alone does not deduplicate `fullVisitorId`.
    ![Quiz Q6 Missing Group By And Not Deduped](screenshots/22_quiz_q6_missing_group_by_and_not_deduped.PNG)

23. **`COUNT(DISTINCT fullVisitorId)` Grouped by Title:** Executed with `COUNT(DISTINCT fullVisitorId)` and `GROUP BY hits_page_pageTitle`, showing `19981` for `Checkout Confirmation` (`1 - 9 of 9` rows).
    ![Query Count Distinct Grouped By Title](screenshots/23_bq_query_count_distinct_grouped_by_title.PNG)

24. **Filtered to `Checkout Confirmation`:** Added `WHERE hits_page_pageTitle = "Checkout Confirmation"`, returning `19981` unique visitors (`1 - 1 of 1` row).
    ![Query Filtered Checkout Confirmation](screenshots/24_bq_query_filtered_checkout_confirmation.PNG)

25. **Task 2 Progress Verified:** Completed **Find the total number of customers went through checkout** (*Assessment Completed!*).
    ![Task 2 Checkout Visitors Verified](screenshots/25_task2_checkout_visitors_verified.PNG)

---

### Task 3: Cities with the Most Transactions & `HAVING` Filtering

26. **Transactions & Distinct Visitors by City:** Ran `geoNetwork_city`, `SUM(totals_transactions)`, and `COUNT(DISTINCT fullVisitorId)` grouped by `geoNetwork_city` (`1 - 50 of 149` rows).
    ![Query City Totals And Distinct Visitors](screenshots/26_bq_query_city_totals_and_distinct_visitors.PNG)

27. **Question 7 Verified:** Confirmed **Mountain View** had the most distinct visitors when ignoring the unavailable dataset value.
    ![Quiz Q7 Mountain View Most Visitors](screenshots/27_quiz_q7_mountain_view_most_visitors.PNG)

28. **Ordered by `distinct_visitors DESC`:** Sorted results descending by `distinct_visitors`, showing `Mountain View` (`2986`) after the unavailable placeholder row.
    ![Query Ordered By Distinct Visitors Desc](screenshots/28_bq_query_ordered_by_distinct_visitors_desc.PNG)

29. **Calculated `avg_products_ordered`:** Added `SUM(totals_transactions) / COUNT(DISTINCT fullVisitorId) AS avg_products_ordered` and ordered descending (`Jakarta` first with `36.28571428571...`).
    ![Query Avg Products Ordered By City](screenshots/29_bq_query_avg_products_ordered_by_city.PNG)

30. **`WHERE` on Alias Error:** Attempted `WHERE avg_products_ordered > 20`, resulting in `Unrecognized name: avg_products_ordered at [9:7]`.
    ![Query Where Alias Error Avg Products](screenshots/30_bq_query_where_alias_error_avg_products.PNG)

31. **Question 8 Verified:** Confirmed you cannot filter aliased or aggregated fields in `WHERE` and must use `HAVING` instead.
    ![Quiz Q8 Filter Aliased Aggregated In Having](screenshots/31_quiz_q8_filter_aliased_aggregated_in_having.PNG)

32. **Filtered with `HAVING avg_products_ordered > 20`:** Replaced `WHERE` with `HAVING avg_products_ordered > 20`, returning `Jakarta` (`36.28571428571...`) as the single matching row (`1 - 1 of 1`).
    ![Query Having Avg Products Over 20 Jakarta](screenshots/32_bq_query_having_avg_products_over_20_jakarta.PNG)

33. **Task 3 Progress Verified:** Completed **List the cities with the most transactions with your ecommerce site** (*Assessment Completed!*).
    ![Task 3 Cities Most Transactions Verified](screenshots/33_task3_cities_most_transactions_verified.PNG)

---

### Task 4: Products by Category & Lab Completion

34. **Product Names and Categories Grouped by Position:** Ran `SELECT hits_product_v2ProductName, hits_product_v2ProductCategory ... GROUP BY 1,2` (`1 - 50 of 989` rows).
    ![Query Product Name Category Group By 1 2](screenshots/34_bq_query_product_name_category_group_by_1_2.PNG)

35. **Question 9 Verified:** Confirmed large `GROUP BY` clauses without aggregations impact performance and miss aggregate metrics.
    ![Quiz Q9 Large Group By And No Aggregates](screenshots/35_quiz_q9_large_group_by_and_no_aggregates.PNG)

36. **Non-Distinct `COUNT()` by Category:** Ran `COUNT(hits_product_v2ProductName)` with `WHERE hits_product_v2ProductName IS NOT NULL` and `GROUP BY hits_product_v2ProductCategory` (`Apparel` first with `15237`, `1 - 23 of 23` rows).
    ![Query Count Products By Category Non Distinct](screenshots/36_bq_query_count_products_by_category_non_distinct.PNG)

37. **Question 10 Verified:** Confirmed `COUNT()` without `DISTINCT` does not return the distinct number of products per category.
    ![Quiz Q10 Count Not Distinct Products](screenshots/37_quiz_q10_count_not_distinct_products.PNG)

38. **Distinct Products per Category (`LIMIT 5`):** Updated to `COUNT(DISTINCT hits_product_v2ProductName)` with `LIMIT 5`, showing `(not set)` first with `387` (`1 - 5 of 5` rows).
    ![Query Count Distinct Products Top 5 Categories](screenshots/38_bq_query_count_distinct_products_top5_categories.PNG)

39. **Question 11 Verified:** Confirmed `(not set)` has the most distinct products offered (`387`).
    ![Quiz Q11 Not Set Most Distinct Products](screenshots/39_quiz_q11_not_set_most_distinct_products.PNG)

40. **Task 4 Progress Verified:** Completed **Find the total number of products in each product category** (*Assessment Completed!*).
    ![Task 4 Total Products By Category Verified](screenshots/40_task4_total_products_by_category_verified.PNG)

41. **Lab Completed (`Score: 100 / 100`):** Finished **Troubleshooting Common SQL Errors with BigQuery** (`ID: GSP408`) with **Score: 100 / 100**.
    ![Lab GSP408 Completed Score 100](screenshots/41_lab_gsp408_completed_score_100.PNG)
