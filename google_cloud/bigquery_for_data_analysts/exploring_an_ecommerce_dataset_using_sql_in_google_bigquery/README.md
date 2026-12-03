# Exploring an Ecommerce Dataset using SQL in Google BigQuery

## Overview

This lab demonstrates how to explore Google Analytics ecommerce session data for the Google Merchandise Store in **Google BigQuery** (`ID: OCBL025`) using Standard SQL. It covers starring the public `data-to-insights` project in the BigQuery Explorer, inspecting schema, metadata, and preview tabs on `data-to-insights.ecommerce.all_sessions_raw` (`21,552,195` rows, `5.63 GB`), identifying duplicate rows across all columns (`615` duplicate groups in `all_sessions_raw`), validating deduplication on `data-to-insights.ecommerce.all_sessions`, running aggregations (`21,493,109` product views and `389,934` unique visitors in the initial query, plus `COUNT(DISTINCT ...)`, `SUM`, `GROUP BY`, `ORDER BY`, `WITH` CTEs), and solving SQL challenges covering product conversion rates, visitor checkout funnel steps (`CASE`), and high-quality abandoned shopping carts (`426` sessions returned), finishing with **Score: 100 / 100**.

---

## Lab Objectives

- Open the BigQuery console in project `qwiklabs-gcp-01-b9fac906ccd4` (`1082589741484`) and star the `data-to-insights` project via `+ Add data → Star a project by name`.
- Explore `data-to-insights.ecommerce.all_sessions_raw` and check for duplicate rows across all columns, then confirm zero duplicates on key columns in `data-to-insights.ecommerce.all_sessions`.
- Write and run SQL queries to compute total views, unique visitors, visitors by `channelGrouping`, distinct product names (`633`), top viewed products (`type = 'PAGE'`), deduplicated visitor product views, orders, units ordered, and average units per order (`avg_per_order`).
- Solve Challenge 1 (conversion rate excluding frisbees with over `1,000` units added/ordered), Challenge 2 (visitor checkout progress by `eCommerceAction_type` with a `CASE` label and cart-to-purchase rate `19988 / 56010 = 35.68%`), and Challenge 3 (high-quality abandoned carts where `sessionQualityDim > 60`, `checkout_progress = '3'`, and no transaction revenue).

---

## BigQuery Exploration & SQL Analytics Architecture

```text
┌───────────────────────────────────────────────────────────┐
│              Starred Public Project in BigQuery           │
│  Project: data-to-insights                                │
│  Dataset: ecommerce                                       │
│    ├── all_sessions_raw (Schema / Details / Preview)      │
│    └── all_sessions (Deduplicated session & item rows)    │
└─────────────────────────────┬─────────────────────────────┘
                              │ Standard SQL Queries (Editor)
                              ▼
┌───────────────────────────────────────────────────────────┐
│                 Analytical & Challenge Outputs            │
│  • Duplicate audit (GROUP BY all fields + HAVING > 1)     │
│  • Visitor, channelGrouping, product & order metrics      │
│  • Challenges: Conversion rate, Funnel CASE, Carts > 60   │
└───────────────────────────────────────────────────────────┘
```

### Dataset & Query Summary

| Component | Resource Identifier | Configuration / Details |
| :--- | :--- | :--- |
| **Lab Project** | `qwiklabs-gcp-01-b9fac906ccd4` | Project number `1082589741484`, student account `student-01-a6635b041f1d@qwiklabs.net`, completed with **Score: 100 / 100** |
| **Source Project & Dataset** | `data-to-insights.ecommerce` | Starred via `+ Add data → Star a project by name`; contains `all_sessions_raw` and `all_sessions` |
| **Deduplication Validation** | `all_sessions_raw` vs `all_sessions` | Uses `GROUP BY ... HAVING num_duplicate_rows > 1` on raw data and `GROUP BY 1..12 HAVING row_count > 1` on `all_sessions` |
| **Core Product Metrics** | `all_sessions` (`type = 'PAGE'`) | Computes `product_views`, `unique_visitors`, `orders`, `quantity_product_ordered`, and `avg_per_order` |
| **SQL Challenges** | Challenges 1, 2 & 3 | Non-frisbee conversion rate (`> 1000` units), `CASE` action labels (`0`–`8`), and high-quality abandoned carts (`sessionQualityDim > 60`) |

---

## Directory Structure

```text
exploring_an_ecommerce_dataset_using_sql_in_google_bigquery/
├── screenshots/                        # 38 step-by-step execution screenshots (.PNG)
├── src/
│   ├── check_duplicates_and_schema.sql # Duplicate checks on all_sessions_raw and all_sessions
│   ├── basic_ecommerce_queries.sql     # Visitor, channel, product, order, and avg_per_order queries
│   └── challenge_queries.sql           # Challenge 1 (conversion), Challenge 2 (CASE), Challenge 3 (carts)
└── README.md                           # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/check_duplicates_and_schema.sql`

```sql
-- 1. Check duplicate records across all columns in all_sessions_raw
#standardSQL
SELECT COUNT(*) AS num_duplicate_rows, *
FROM `data-to-insights.ecommerce.all_sessions_raw`
GROUP BY
  fullVisitorId, channelGrouping, time, country, city, totalTransactionRevenue,
  transactions, timeOnSite, pageviews, sessionQualityDim, date, visitId, type,
  productRefundAmount, productQuantity, productPrice, productRevenue, productSKU,
  v2ProductName, v2ProductCategory, productVariant, currencyCode, itemQuantity,
  itemRevenue, transactionRevenue, transactionId, pageTitle, searchKeyword,
  pagePathLevel1, eCommerceAction_type, eCommerceAction_step, eCommerceAction_option
HAVING num_duplicate_rows > 1;

-- 2. Confirm uniqueness on key fields in deduplicated table all_sessions
#standardSQL
# schema: [https://support.google.com/analytics/answer/3437719?hl=es-ES](https://support.google.com/analytics/answer/3437719?hl=es-ES)
SELECT
  fullVisitorId, # the unique visitor ID
  visitId, # a visitor can have multiple visits
  date, # session date stored as string YYYYMMDD
  time, # time of the individual site hit (can be 0 to many per visitor session)
  v2ProductName, # not unique since a product can have variants like Color
  productSKU, # unique for each product
  type, # a visitor can visit Pages and/or can trigger Events (even at the same time)
  eCommerceAction_type, # maps to ‘add to cart', ‘completed checkout'
  eCommerceAction_step,
  eCommerceAction_option,
  transactionRevenue, # revenue of the order
  transactionId, # unique identifier for revenue bearing transaction
  COUNT(*) AS row_count
FROM `data-to-insights.ecommerce.all_sessions`
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
HAVING row_count > 1; # find duplicates
```

### `src/basic_ecommerce_queries.sql`

```sql
-- 1. Total product views and unique visitors
#standardSQL
SELECT
  COUNT(*) AS product_views,
  COUNT(DISTINCT fullVisitorId) AS unique_visitors
FROM `data-to-insights.ecommerce.all_sessions`;

-- 2. Unique visitors by referring channelGrouping
#standardSQL
SELECT
  COUNT(DISTINCT fullVisitorId) AS unique_visitors,
  channelGrouping
FROM `data-to-insights.ecommerce.all_sessions`
GROUP BY channelGrouping
ORDER BY channelGrouping DESC;

-- 3. Alphabetical list of distinct product names
#standardSQL
SELECT
  (v2ProductName) AS ProductName
FROM `data-to-insights.ecommerce.all_sessions`
GROUP BY ProductName
ORDER BY ProductName;

-- 4. Top 5 most viewed products (type = 'PAGE')
#standardSQL
SELECT
  COUNT(*) AS product_views,
  (v2ProductName) AS ProductName
FROM `data-to-insights.ecommerce.all_sessions`
WHERE type = 'PAGE'
GROUP BY v2ProductName
ORDER BY product_views DESC
LIMIT 5;

-- 5. Bonus: Top 5 unique product views per visitor (deduplicated per visitor + product)
#standardSQL
WITH unique_product_views_by_person AS (
  -- find each unique product viewed by each visitor
  SELECT
    fullVisitorId,
    (v2ProductName) AS ProductName
  FROM `data-to-insights.ecommerce.all_sessions`
  WHERE type = 'PAGE'
  GROUP BY fullVisitorId, v2ProductName
)
-- aggregate the top viewed products and sort them
SELECT
  COUNT(*) AS unique_view_count,
  ProductName
FROM unique_product_views_by_person
GROUP BY ProductName
ORDER BY unique_view_count DESC
LIMIT 5;

-- 6. Top 5 viewed products with orders and total units ordered
#standardSQL
SELECT
  COUNT(*) AS product_views,
  COUNT(productQuantity) AS orders,
  SUM(productQuantity) AS quantity_product_ordered,
  v2ProductName
FROM `data-to-insights.ecommerce.all_sessions`
WHERE type = 'PAGE'
GROUP BY v2ProductName
ORDER BY product_views DESC
LIMIT 5;

-- 7. Top 5 viewed products including average units per order (avg_per_order)
#standardSQL
SELECT
  COUNT(*) AS product_views,
  COUNT(productQuantity) AS orders,
  SUM(productQuantity) AS quantity_product_ordered,
  SUM(productQuantity) / COUNT(productQuantity) AS avg_per_order,
  (v2ProductName) AS ProductName
FROM `data-to-insights.ecommerce.all_sessions`
WHERE type = 'PAGE'
GROUP BY v2ProductName
ORDER BY product_views DESC
LIMIT 5;
```

### `src/challenge_queries.sql`

```sql
-- Challenge 1: Conversion rate for non-frisbee products with quantity_product_added > 1000
#standardSQL
SELECT
  COUNT(*) AS product_views,
  COUNT(productQuantity) AS potential_orders,
  SUM(productQuantity) AS quantity_product_added,
  (COUNT(productQuantity) / COUNT(*)) AS conversion_rate,
  v2ProductName
FROM `data-to-insights.ecommerce.all_sessions`
WHERE LOWER(v2ProductName) NOT LIKE '%frisbee%'
GROUP BY v2ProductName
HAVING quantity_product_added > 1000
ORDER BY conversion_rate DESC
LIMIT 10;

-- Challenge 2: Unique visitors by eCommerceAction_type (with CASE label mapping)
#standardSQL
SELECT
  COUNT(DISTINCT fullVisitorId) AS number_of_unique_visitors,
  eCommerceAction_type,
  CASE eCommerceAction_type
    WHEN '0' THEN 'Unknown'
    WHEN '1' THEN 'Click through of product lists'
    WHEN '2' THEN 'Product detail views'
    WHEN '3' THEN 'Add product(s) to cart'
    WHEN '4' THEN 'Remove product(s) from cart'
    WHEN '5' THEN 'Check out'
    WHEN '6' THEN 'Completed purchase'
    WHEN '7' THEN 'Refund of purchase'
    WHEN '8' THEN 'Checkout options'
    ELSE 'ERROR'
  END AS eCommerceAction_type_label
FROM `data-to-insights.ecommerce.all_sessions`
GROUP BY eCommerceAction_type
ORDER BY eCommerceAction_type;

-- Challenge 3: Abandoned carts from high quality sessions (sessionQualityDim > 60)
#standardSQL
# high quality abandoned carts
SELECT
  #unique_session_id
  CONCAT(fullVisitorId, CAST(visitId AS STRING)) AS unique_session_id,
  sessionQualityDim,
  SUM(productRevenue) AS transaction_revenue,
  MAX(eCommerceAction_type) AS checkout_progress
FROM `data-to-insights.ecommerce.all_sessions`
WHERE sessionQualityDim > 60 # high quality session
GROUP BY unique_session_id, sessionQualityDim
HAVING
  checkout_progress = '3' # 3 = added to cart
  AND (transaction_revenue = 0 OR transaction_revenue IS NULL);
```

---

## Step-by-Step Execution & Verification Evidence

### Lab Setup & Starring `data-to-insights` (Task 1)

1. **Lab Initialization:** Started **Exploring an Ecommerce Dataset using SQL in Google BigQuery** (`ID: OCBL025`) and retrieved temporary credentials (`student-01-a6635b041f1d@qwiklabs.net`, `Project ID: qwiklabs-gcp-01-b9fac906ccd4`).
   ![Lab Overview and Credentials](screenshots/01_lab_overview_credentials.PNG)

2. **GCP Account Welcome:** Accepted the temporary account notice (**I understand**).
   ![GCP Account Welcome](screenshots/02_gcp_account_welcome.PNG)

3. **Terms of Service Agreement:** Selected country (`Spain`), agreed to the Google Cloud Platform Terms of Service, and clicked **Agree and continue** in project `qwiklabs-gcp-01-b9fac906ccd4` (`1082589741484`).
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service.PNG)

4. **GCP Console Overview & BigQuery Navigation:** Opened the Google Cloud Console for project `qwiklabs-gcp-01-b9fac906ccd4` and selected **BigQuery** from the left navigation menu.
   ![GCP Dashboard Overview](screenshots/04_gcp_dashboard_overview.PNG)

5. **BigQuery Studio Welcome Dialog:** Closed the *Welcome to BigQuery in the Cloud Console* dialog by clicking **Done**.
   ![BigQuery Welcome Dialog](screenshots/05_bq_welcome_dialog.PNG)

6. **Explorer `+ Add data` Action:** Located and clicked **+ Add data** in the BigQuery **Explorer** pane.
   ![BigQuery Explorer Add Data Button](screenshots/06_bq_explorer_add_data_button.PNG)

7. **Selecting `Star a project by name`:** Chose **Star a project by name** from the **Add data** options.
   ![BigQuery Add Data Star Project Option](screenshots/07_bq_add_data_star_project_option.PNG)

8. **Entering `data-to-insights` Project Name:** Entered `data-to-insights` in the **Star a project** dialog and clicked **Star**.
   ![BigQuery Star Project Dialog Input](screenshots/08_bq_star_project_dialog_input.PNG)

9. **Project Starred Confirmation:** Confirmed `'data-to-insights' was starred.` and saw `data-to-insights` listed in the **Explorer** pane.
   ![BigQuery Project Starred Notification](screenshots/09_bq_project_starred_notification.PNG)

10. **Expanding `data-to-insights`:** Expanded `data-to-insights` in the **Explorer** pane to view its **Datasets**.
    ![BigQuery Data to Insights Expanded](screenshots/10_bq_data_to_insights_expanded.PNG)

---

### Exploring Metadata & Deduplicating Records (Task 2)

11. **Listing Datasets in `data-to-insights`:** Opened **Datasets** under `data-to-insights` and selected the `ecommerce` dataset.
    ![BigQuery Datasets List Ecommerce](screenshots/11_bq_datasets_list_ecommerce.PNG)

12. **Viewing Tables in `ecommerce`:** Listed the tables inside `ecommerce` and selected `all_sessions_raw`.
    ![BigQuery Ecommerce Tables All Sessions Raw](screenshots/12_bq_ecommerce_tables_all_sessions_raw.PNG)

13. **Inspecting `all_sessions_raw` Details:** Viewed the **Details** tab of `data-to-insights.ecommerce.all_sessions_raw`, showing `21,552,195` rows and `5.63 GB` of logical data.
    ![BigQuery All Sessions Raw Details Metadata](screenshots/13_bq_all_sessions_raw_details_metadata.PNG)

14. **Metadata Quiz — Data Types Tab:** Answered that the **Schema** tab displays field names, types, modes, and descriptions.
    ![Quiz UI Tab Data Types Schema](screenshots/14_quiz_ui_tab_data_types_schema.PNG)

15. **Metadata Quiz — Dataset Row Count:** Answered **Over 21 million** rows based on the `21,552,195` count in **Details**.
    ![Quiz Rows in Dataset Over 21M](screenshots/15_quiz_rows_in_dataset_over_21m.PNG)

16. **Querying Duplicates in `all_sessions_raw`:** Ran the `GROUP BY` query across all columns with `HAVING num_duplicate_rows > 1` (`5.63 GB` processed).
    ![BigQuery Query Duplicates All Sessions Raw](screenshots/16_bq_query_duplicates_all_sessions_raw.PNG)

17. **Duplicate Audit Quiz:** Confirmed there are `615` duplicate record groups in `all_sessions_raw`.
    ![Quiz Duplicate Records 615](screenshots/17_quiz_duplicate_records_615.PNG)

18. **Verifying Deduplication on `all_sessions`:** Executed the uniqueness check on `data-to-insights.ecommerce.all_sessions` (`GROUP BY 1..12 HAVING row_count > 1`) and verified there is no duplicate data to display.
    ![BigQuery Query No Duplicates All Sessions](screenshots/18_bq_query_no_duplicates_all_sessions.PNG)

19. **Task 2 Checkpoint Verified:** Completed **Identify Duplicate Records and Analyze the 'all_sessions' Table.** (*Assessment Completed!*).
    ![Task 2 Checkpoint Verified](screenshots/19_task2_checkpoint_verified.PNG)

---

### Basic SQL Queries on Ecommerce Data (Task 3)

20. **Total Product Views & Unique Visitors:** Ran the initial Task 3 query on `data-to-insights.ecommerce.all_sessions`, returning `21,493,109` `product_views` and `389,934` `unique_visitors`.
    ![BigQuery Query Total Views Unique Visitors](screenshots/20_bq_query_total_views_unique_visitors.PNG)

21. **Unique Visitors by Referring Channel:** Queried `unique_visitors` grouped by `channelGrouping` ordered descending (`Organic Search` `211993`, `Direct` `75688`, `Referral` `57308`, `Social` `38101`, `Paid Search` `11865`, `Affiliates` `5966`, `Display` `3067`, `(Other)` `62`).
    ![BigQuery Query Unique Visitors by Channel](screenshots/21_bq_query_unique_visitors_by_channel.PNG)

22. **Distinct Product Names Alphabetically:** Queried distinct `v2ProductName` values ordered alphabetically (`1 - 50 of 633` rows returned).
    ![BigQuery Query Distinct Product Names](screenshots/22_bq_query_distinct_product_names.PNG)

23. **Quiz — Deduplication Clause:** Answered **GROUP BY** as the clause that deduplicates rows in the product name query.
    ![Quiz Deduplication Clause GROUP BY](screenshots/23_quiz_deduplication_clause_group_by.PNG)

24. **Quiz — Total Distinct Products:** Confirmed `633` distinct product names were returned in total.
    ![Quiz Distinct Products 633](screenshots/24_quiz_distinct_products_633.PNG)

25. **Top 5 Most Viewed Products (`type = 'PAGE'`):** Ran the top-5 product views query (`826.31 MB` processed) ordered descending by `product_views`.
    ![BigQuery Query Top 5 Viewed Products](screenshots/25_bq_query_top5_viewed_products.PNG)

26. **Bonus — Top 5 Unique Visitor Product Views:** Used the `unique_product_views_by_person` CTE to count distinct visitor-product pairs (`unique_view_count`) without double-counting repeat views by the same visitor.
    ![BigQuery Query Top 5 Unique Visitor Views](screenshots/26_bq_query_top5_unique_visitor_views.PNG)

27. **Top 5 Viewed Products with Orders & Units Ordered:** Expanded the query (`829.11 MB` processed) to include `orders` (`COUNT(productQuantity)`) and `quantity_product_ordered` (`SUM(productQuantity)`).
    ![BigQuery Query Top 5 Views Orders Quantity](screenshots/27_bq_query_top5_views_orders_quantity.PNG)

28. **Quiz — Most Viewed vs. Most Ordered:** Answered **False** (the highest-viewed product did not have the highest `orders` or `quantity_product_ordered`).
    ![Quiz Most Views Most Orders False](screenshots/28_quiz_most_views_most_orders_false.PNG)

29. **Quiz — `orders` vs. `quantity_product_ordered`:** Confirmed that `orders` is the number of orders while `quantity_product_ordered` is the number of items ordered.
    ![Quiz Orders vs Quantity Ordered](screenshots/29_quiz_orders_vs_quantity_ordered.PNG)

30. **Top 5 Viewed Products with Average Units per Order:** Added `avg_per_order` (`SUM(productQuantity) / COUNT(productQuantity)`), confirming `22 oz YouTube Bottle Infuser` leads among the top 5 with ~`9.39` units per order.
    ![BigQuery Query Top 5 Avg per Order](screenshots/30_bq_query_top5_avg_per_order.PNG)

31. **Quiz — Highest `avg_per_order`:** Answered **22 oz YouTube Bottle Infuser** as having the highest `avg_per_order`.
    ![Quiz Highest Avg per Order Bottle](screenshots/31_quiz_highest_avg_per_order_bottle.PNG)

---

### SQL Practice Challenges & Lab Completion (Task 4)

32. **Challenge 1 — Conversion Rate Query:** Ran the conversion rate query (`LOWER(v2ProductName) NOT LIKE '%frisbee%'`, `HAVING quantity_product_added > 1000`, `ORDER BY conversion_rate DESC LIMIT 10`).
    ![BigQuery Challenge 1 Conversion Rate Top 10](screenshots/32_bq_challenge1_conversion_rate_top10.PNG)

33. **Challenge 1 — Answers & Summary:** Documented the Challenge 1 answers (`705.36 MB` processed) directly alongside the query.
    ![BigQuery Challenge 1 Answers Notes](screenshots/33_bq_challenge1_answers_notes.PNG)

34. **Challenge 2 — Unique Visitors by `eCommerceAction_type`:** Queried `COUNT(DISTINCT fullVisitorId)` grouped by `eCommerceAction_type` (`0` through `6`).
    ![BigQuery Challenge 2 Action Type Counts](screenshots/34_bq_challenge2_action_type_counts.PNG)

35. **Challenge 2 Bonus — `CASE` Labels:** Added `eCommerceAction_type_label` using a `CASE` statement mapping action codes `'0'` through `'8'`.
    ![BigQuery Challenge 2 CASE Labels](screenshots/35_bq_challenge2_case_labels.PNG)

36. **Challenge 2 Bonus — Cart-to-Purchase Percentage:** Executed the `CASE` query (`489.46 MB` processed) and noted `19988 / 56010 = .3568` (`35.68%`).
    ![BigQuery Challenge 2 Conversion Calc Note](screenshots/36_bq_challenge2_conversion_calc_note.PNG)

37. **Challenge 3 — High-Quality Abandoned Carts:** Queried `CONCAT(fullVisitorId, CAST(visitId AS STRING)) AS unique_session_id` where `sessionQualityDim > 60`, `checkout_progress = '3'`, and `transaction_revenue = 0 OR transaction_revenue IS NULL` (`1 - 50 of 426` rows, `664.82 MB`).
    ![BigQuery Challenge 3 Abandoned Carts](screenshots/37_bq_challenge3_abandoned_carts.PNG)

38. **Lab Completion:** Completed **Exploring an Ecommerce Dataset using SQL in Google BigQuery** (`ID: OCBL025`) with **Score: 100 / 100** and **End** button available.
    ![Lab Completed Score 100](screenshots/38_lab_completed_score_100_end.PNG)
