# Troubleshooting and Solving Data Join Pitfalls

## Overview

This lab covers exploring key uniqueness, diagnosing join pitfalls, and choosing the right SQL `JOIN` strategy in BigQuery (`ID: GSP412`). Starting from creating the `ecommerce` dataset in project `qwiklabs-gcp-00-e0be6f1ce03d` and pinning the public `data-to-insights` project, the lab investigates many-to-many SKU/product-name relationships in `all_sessions_raw` and `products`, triple-counted stock levels (`462` instead of `154`), missing records across `INNER JOIN` (`1,090`), `LEFT JOIN` (`819` missing in inventory), `RIGHT JOIN` (`2` missing on website), and `FULL JOIN` (`821` total unmatched), as well as row multiplication in a `CROSS JOIN` (`82` rows expanding to `246` rows when adding two discount rows), finishing with **Score: 100 / 100**.

---

## Lab Objectives

- Create a new BigQuery dataset titled `ecommerce` in the lab project and pin `data-to-insights` in Explorer via **+ Add data > Star a project by name**.
- Inspect `data-to-insights.ecommerce.all_sessions_raw` schema and identify non-unique key relationships (`2,273` SKU/product-name pairs vs. `1,909` distinct SKUs).
- Diagnose unintentional multiplication (`462` vs. `154` stock for SKU `GGOEGPJC019099`) when joining on a SKU with multiple product name variants and deduplicate names via `ARRAY_AGG(DISTINCT ...)`.
- Compare `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, and `FULL JOIN` to uncover `819` website SKUs missing from inventory, `2` inventory SKUs missing from website sessions, and `821` total unmatched SKUs.
- Observe how adding rows to `ecommerce.site_wide_promotion` (`0.05`, `0.04`, `0.03`) multiplies `CROSS JOIN` output on `82` clearance products from `82` to `246` rows, and complete the lab with **Score: 100 / 100**.

---

## Join & Troubleshooting Architecture

```text
┌───────────────────────────────────────────────────────────┐
│        BigQuery Explorer (+ Add data > Star project)      │
│             Pinned Project: data-to-insights              │
└─────────────────────────────┬─────────────────────────────┘
                              │ Standard SQL Joins & Audits
                              ▼
┌───────────────────────────────────────────────────────────┐
│  all_sessions_raw (1,909 distinct SKUs) ◄──► products     │
│  ├── INNER JOIN: 1,090 matched SKUs                       │
│  ├── LEFT JOIN (inventory.SKU IS NULL): 819 missing       │
│  ├── RIGHT JOIN (website.productSKU IS NULL): 2 missing   │
│  └── FULL JOIN (either IS NULL): 821 unmatched SKUs       │
└─────────────────────────────┬─────────────────────────────┘
                              │ CROSS JOIN (Clearance)
                              ▼
┌───────────────────────────────────────────────────────────┐
│   Lab Project Dataset: ecommerce.site_wide_promotion      │
│   1 row (0.05) -> 82 rows  |  3 rows -> 246 rows (3x)     │
└───────────────────────────────────────────────────────────┘
```

### Lab Summary & Key Findings

| Area | Identifier / Details | Key Outcome / Findings |
| :--- | :--- | :--- |
| **Lab & Project** | `GSP412`, project `qwiklabs-gcp-00-e0be6f1ce03d` | Student account `student-01-8aec877c9cce@qwiklabs.net`, dataset `ecommerce` created, completed with **Score: 100 / 100** |
| **SKU vs. Product Name** | `all_sessions_raw` (`productSKU`, `v2ProductName`) | `2,273` distinct SKU/name combinations across `1,909` distinct SKUs; multiple names per SKU cause join multiplication |
| **Stock Triple-Count** | SKU `GGOEGPJC019099` (`products.stockLevel = 154`) | Joining with 3 product name variants produces `SUM(stockLevel) = 462` (`3 x 154`) |
| **Join Coverage** | `all_sessions_raw` vs. `products` | `1,090` `INNER JOIN` matches; `819` missing in inventory (`LEFT JOIN`); `2` missing on website (`RIGHT JOIN`); `821` total (`FULL JOIN`) |
| **Cross Join Promo** | `ecommerce.site_wide_promotion` (`%Clearance%`) | `82` clearance products return `82` rows with 1 discount and `246` rows (`3` per SKU) after inserting `.04` and `.03` |

---

## Directory Structure

```text
troubleshooting_and_solving_data_join_pitfalls/
├── screenshots/                 # 54 step-by-step execution screenshots (.PNG)
├── src/
│   └── join_pitfalls_queries.sql # SQL queries used across Tasks 4–6
└── README.md                    # Lab documentation, architecture diagram, and evidence
```

---

## Source Code (`src/`)

### `src/join_pitfalls_queries.sql`

```sql
-- Task 4.1: Distinct product SKUs and names in website sessions (2,273 rows)
#standardSQL
# how many products are on the website?
SELECT DISTINCT
  productSKU,
  v2ProductName
FROM `data-to-insights.ecommerce.all_sessions_raw`;

-- Task 4.2: Distinct product SKUs count (1,909 rows)
#standardSQL
# find the count of unique SKUs
SELECT DISTINCT
  productSKU
FROM `data-to-insights.ecommerce.all_sessions_raw`;

-- Task 4.3: Product names associated with more than one SKU
SELECT
  v2ProductName,
  COUNT(DISTINCT productSKU) AS SKU_count,
  STRING_AGG(DISTINCT productSKU LIMIT 5) AS SKU
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE productSKU IS NOT NULL
GROUP BY v2ProductName
HAVING SKU_count > 1
ORDER BY SKU_count DESC;

-- Task 4.4: SKUs associated with more than one product name
SELECT
  productSKU,
  COUNT(DISTINCT v2ProductName) AS product_count,
  STRING_AGG(DISTINCT v2ProductName LIMIT 5) AS product_name
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE v2ProductName IS NOT NULL
GROUP BY productSKU
HAVING product_count > 1
ORDER BY product_count DESC;

-- Task 5.1: Inspect product names for SKU 'GGOEGPJC019099'
SELECT DISTINCT
  v2ProductName,
  productSKU
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE productSKU = 'GGOEGPJC019099';

-- Task 5.2: Check inventory stockLevel for SKU 'GGOEGPJC019099' (154)
SELECT
  SKU,
  name,
  stockLevel
FROM `data-to-insights.ecommerce.products`
WHERE SKU = 'GGOEGPJC019099';

-- Task 5.3: Join pitfall - stockLevel repeated per product name variant
SELECT DISTINCT
  website.v2ProductName,
  website.productSKU,
  inventory.stockLevel
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
JOIN `data-to-insights.ecommerce.products` AS inventory
  ON website.productSKU = inventory.SKU
WHERE productSKU = 'GGOEGPJC019099';

-- Task 5.4: Triple counting pitfall - SUM(stockLevel) returns 462 instead of 154
WITH inventory_per_sku AS (
  SELECT DISTINCT
    website.v2ProductName,
    website.productSKU,
    inventory.stockLevel
  FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
  JOIN `data-to-insights.ecommerce.products` AS inventory
    ON website.productSKU = inventory.SKU
  WHERE productSKU = 'GGOEGPJC019099'
)
SELECT
  productSKU,
  SUM(stockLevel) AS total_inventory
FROM inventory_per_sku
GROUP BY productSKU;

-- Task 6.1: Deduplicate names per SKU using ARRAY_AGG
SELECT
  productSKU,
  ARRAY_AGG(DISTINCT v2ProductName) AS push_all_names_into_array
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE productSKU = 'GGOEGAAX0098'
GROUP BY productSKU;

SELECT
  productSKU,
  ARRAY_AGG(DISTINCT v2ProductName LIMIT 1) AS push_all_names_into_array
FROM `data-to-insights.ecommerce.all_sessions_raw`
WHERE productSKU = 'GGOEGAAX0098'
GROUP BY productSKU;

-- Task 6.2: INNER JOIN returns 1,090 matched SKUs (819 missing from inventory)
#standardSQL
SELECT DISTINCT
  website.productSKU
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
JOIN `data-to-insights.ecommerce.products` AS inventory
  ON website.productSKU = inventory.SKU;

#standardSQL
# pull ID fields from both tables
SELECT DISTINCT
  website.productSKU AS website_SKU,
  inventory.SKU AS inventory_SKU
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
JOIN `data-to-insights.ecommerce.products` AS inventory
  ON website.productSKU = inventory.SKU;

-- Task 6.3: LEFT JOIN retains all 1,909 website SKUs; filter 819 missing in inventory
#standardSQL
# the secret is in the JOIN type
# pull ID fields from both tables
SELECT DISTINCT
  website.productSKU AS website_SKU,
  inventory.SKU AS inventory_SKU
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
LEFT JOIN `data-to-insights.ecommerce.products` AS inventory
  ON website.productSKU = inventory.SKU;

#standardSQL
# find product SKUs in website table but not in product inventory table
SELECT DISTINCT
  website.productSKU AS website_SKU,
  inventory.SKU AS inventory_SKU
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
LEFT JOIN `data-to-insights.ecommerce.products` AS inventory
  ON website.productSKU = inventory.SKU
WHERE inventory.SKU IS NULL;

#standardSQL
# you can even pick one and confirm
SELECT *
FROM `data-to-insights.ecommerce.products`
WHERE SKU = 'GGOEGATJ060517';

-- Task 6.4: RIGHT JOIN finds 2 inventory SKUs missing from website sessions
#standardSQL
# reverse the join
# find records in website but not in inventory
SELECT DISTINCT
  website.productSKU AS website_SKU,
  inventory.SKU AS inventory_SKU
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
RIGHT JOIN `data-to-insights.ecommerce.products` AS inventory
  ON website.productSKU = inventory.SKU
WHERE website.productSKU IS NULL;

#standardSQL
# what are these products?
# add more fields in the SELECT STATEMENT
SELECT DISTINCT
  website.productSKU AS website_SKU,
  inventory.*
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
RIGHT JOIN `data-to-insights.ecommerce.products` AS inventory
  ON website.productSKU = inventory.SKU
WHERE website.productSKU IS NULL;

-- Task 6.5: FULL JOIN finds all 821 unmatched SKUs across both tables (819 + 2)
#standardSQL
SELECT DISTINCT
  website.productSKU AS website_SKU,
  inventory.SKU AS inventory_SKU
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
FULL JOIN `data-to-insights.ecommerce.products` AS inventory
  ON website.productSKU = inventory.SKU
WHERE website.productSKU IS NULL OR inventory.SKU IS NULL;

-- Task 6.6: CROSS JOIN promotion table & row multiplication pitfall
#standardSQL
CREATE OR REPLACE TABLE ecommerce.site_wide_promotion AS
SELECT .05 AS discount;

SELECT DISTINCT
  productSKU,
  v2ProductCategory,
  discount
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
CROSS JOIN ecommerce.site_wide_promotion
WHERE v2ProductCategory LIKE '%Clearance%';

INSERT INTO ecommerce.site_wide_promotion (discount)
VALUES (.04),
       (.03);

SELECT discount
FROM ecommerce.site_wide_promotion;

SELECT DISTINCT
  productSKU,
  v2ProductCategory,
  discount
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
CROSS JOIN ecommerce.site_wide_promotion
WHERE v2ProductCategory LIKE '%Clearance%';

#standardSQL
SELECT DISTINCT
  productSKU,
  v2ProductCategory,
  discount
FROM `data-to-insights.ecommerce.all_sessions_raw` AS website
CROSS JOIN ecommerce.site_wide_promotion
WHERE v2ProductCategory LIKE '%Clearance%'
  AND productSKU = 'GGOEGOLC013299';
```

---

## Step-by-Step Execution & Verification Evidence

### Task 1 & Task 2: Creating `ecommerce` Dataset and Pinning `data-to-insights`

1. **Lab Initialization (`ID: GSP412`):** Started **Troubleshooting and Solving Data Join Pitfalls** (`Score: 0 / 100`) with credentials `student-01-8aec877c9cce@qwiklabs.net` and project `qwiklabs-gcp-00-e0be6f1ce03d`.
   ![Lab Overview GSP412](screenshots/01_lab_overview_gsp412_credentials.PNG)

2. **Google Account Welcome Screen:** Clicked **I understand** on the student account welcome screen.
   ![GCP Account Welcome Screen](screenshots/02_gcp_account_welcome_screen.PNG)

3. **Google Cloud Terms of Service:** Selected **Spain** and clicked **Agree and continue** for account `student 0062a88f`.
   ![GCP Terms of Service](screenshots/03_gcp_terms_of_service_dialog.PNG)

4. **Opening Create Dataset Menu:** Clicked the three dots next to project `qwiklabs-gcp-00-e0be6f1ce03d` in BigQuery Explorer and selected **Create dataset**.
   ![Create Dataset Menu](screenshots/04_bq_explorer_create_dataset_menu.PNG)

5. **Configuring `ecommerce` Dataset:** Entered `ecommerce` as the **Dataset ID** and clicked **Create dataset**.
   ![Create Dataset Ecommerce Dialog](screenshots/05_bq_create_dataset_ecommerce_dialog.PNG)

6. **Dataset Created:** Confirmed `ecommerce` appears under the project with the `"ecommerce" created.` toast.
   ![Dataset Ecommerce Created](screenshots/06_bq_dataset_ecommerce_created.PNG)

7. **Task 1 Verified:** Completed **Create a new dataset** (*Success: Create a new dataset*).
   ![Task 1 Create Dataset Verified](screenshots/07_task1_create_dataset_verified.PNG)

8. **Opening `+ Add data`:** Clicked **+ Add data** in BigQuery Explorer to pin the public dataset project.
   ![Add Data Button](screenshots/08_bq_explorer_add_data_button.PNG)

9. **Selecting `Star a project by name`:** Chose **Star a project by name** from the **Add data** options.
   ![Star Project By Name](screenshots/09_bq_add_data_star_project_by_name.PNG)

10. **Entering `data-to-insights`:** Typed `data-to-insights` in the **Star a project** dialog and highlighted **Star**.
    ![Star Project Data To Insights](screenshots/10_bq_star_a_project_data_to_insights.PNG)

11. **Project Starred:** Confirmed `data-to-insights` is starred with `'data-to-insights' was starred.`.
    ![Data To Insights Starred](screenshots/11_bq_explorer_data_to_insights_starred.PNG)

---

### Task 3 & Task 4: Exploring Fields, SKUs, and Product Names

12. **Browsing `all_sessions_raw`:** Expanded `data-to-insights > ecommerce` and selected `all_sessions_raw`.
    ![Explorer Ecommerce All Sessions Raw](screenshots/12_bq_explorer_ecommerce_all_sessions_raw.PNG)

13. **Schema Inspection:** Opened the **Schema** tab of `all_sessions_raw` to review `fullVisitorId`, `productSKU`, `v2ProductName`, and other fields.
    ![Schema All Sessions Raw Fields](screenshots/13_bq_schema_all_sessions_raw_fields.PNG)

14. **Distinct SKU & Product Name Query:** Ran `SELECT DISTINCT productSKU, v2ProductName` on `all_sessions_raw`, returning `1 - 50 of 2273` rows.
    ![Distinct SKU Product Name 2273](screenshots/14_bq_query_distinct_sku_product_name_2273.PNG)

15. **Row Count Question Verified:** Confirmed `2,273 products and SKUs` are returned.
    ![Quiz Q1 2273 Products And SKUs](screenshots/15_quiz_q1_2273_products_and_skus.PNG)

16. **Distinct SKU Query:** Ran `SELECT DISTINCT productSKU` on `all_sessions_raw`, returning `1 - 50 of 1909` unique SKUs.
    ![Distinct SKU Only 1909](screenshots/16_bq_query_distinct_sku_only_1909.PNG)

17. **Distinct SKU Questions Verified:** Confirmed `1,909 distinct SKUs` and that multiple product names can share the same SKU.
    ![Quiz Q2 1909 Distinct SKUs And Reason](screenshots/17_quiz_q2_1909_distinct_skus_and_reason.PNG)

18. **SKUs per Product Name (`STRING_AGG`):** Grouped by `v2ProductName` with `HAVING SKU_count > 1`, showing `Waze Womens Typography Sho...` with `12` SKUs (`1 - 50 of 493` rows).
    ![SKUs Per Product Name String Agg](screenshots/18_bq_query_skus_per_product_name_string_agg.PNG)

19. **Product-to-SKU Questions Verified:** Confirmed some product names have more than one SKU (`Yes`) and `Waze Womens Typography Short Sleeve Tee` has the most.
    ![Quiz Q3 Multiple SKUs Waze Tee](screenshots/19_quiz_q3_multiple_skus_waze_tee.PNG)

20. **Product Names per SKU (`STRING_AGG`):** Grouped by `productSKU` with `HAVING product_count > 1`, showing `GGOEGAAX0098` with `3` product names (`1 - 50 of 347` rows).
    ![Product Names Per SKU String Agg](screenshots/20_bq_query_product_names_per_sku_string_agg.PNG)

21. **SKU-to-Name Question Verified:** Confirmed single SKUs can associate with multiple similar but slightly different product names.
    ![Quiz Q4 Similar Product Names Per SKU](screenshots/21_quiz_q4_similar_product_names_per_sku.PNG)

22. **Task 4 Verified:** Completed **Identify a key field in your ecommerce dataset** (*Success: Identify a key field in your ecommerce dataset*).
    ![Task 4 Identify Key Field Verified](screenshots/22_task4_identify_key_field_verified.PNG)

---

### Task 5: Non-Unique Key Pitfall & Triple Counting

23. **Inspecting SKU `GGOEGPJC019099` Names:** Queried `v2ProductName` and `productSKU` for `'GGOEGPJC019099'`, returning 3 name variations.
    ![Dog Frisbee SKU Names](screenshots/23_bq_query_dog_frisbee_sku_names.PNG)

24. **Frisbee Name Question Verified:** Confirmed the names are mostly the same except for a few characters.
    ![Quiz Q5 Frisbee Names Mostly Same](screenshots/24_quiz_q5_frisbee_names_mostly_same.PNG)

25. **Inventory Stock for SKU `GGOEGPJC019099`:** Queried `data-to-insights.ecommerce.products`, returning 1 row with `stockLevel` of `154`.
    ![Products Inventory Frisbee 154](screenshots/25_bq_query_products_inventory_frisbee_154.PNG)

26. **Inventory Questions Verified:** Confirmed the SKU is unique in inventory (`1` record) with `154` items in stock.
    ![Quiz Q6 Inventory Unique SKU 154 Stock](screenshots/26_quiz_q6_inventory_unique_sku_154_stock.PNG)

27. **Joining Website & Inventory on SKU:** Joined `all_sessions_raw` and `products` for `'GGOEGPJC019099'`, showing `stockLevel` (`154`) repeated across 3 rows.
    ![Join Website Inventory Triple Row](screenshots/27_bq_query_join_website_inventory_triple_row.PNG)

28. **Join Stock Question Verified:** Confirmed `stockLevel` appears three times—once per product name variant.
    ![Quiz Q7 Join Shows Stock Three Times](screenshots/28_quiz_q7_join_shows_stock_three_times.PNG)

29. **Summing Stock Causes Triple Count (`462`):** Used CTE `inventory_per_sku` and `SUM(stockLevel)`, returning `total_inventory = 462` instead of `154`.
    ![Sum StockLevel Triple Count 462](screenshots/29_bq_query_sum_stocklevel_triple_count_462.PNG)

30. **Triple Counting Question Verified:** Confirmed the stock shows `462` due to counting `154` three times.
    ![Quiz Q8 Triple Counting 462 Error](screenshots/30_quiz_q8_triple_counting_462_error.PNG)

31. **Task 5 Verified:** Completed **Pitfall: non-unique key** (*Success: Pitfall: non-unique key*).
    ![Task 5 Pitfall Non Unique Key Verified](screenshots/31_task5_pitfall_non_unique_key_verified.PNG)

---

### Task 6: Solving Join Pitfalls (`ARRAY_AGG`, `INNER`, `LEFT`, `RIGHT`, `FULL`, `CROSS`)

32. **Array Aggregation of Names:** Ran `ARRAY_AGG(DISTINCT v2ProductName)` for `'GGOEGAAX0098'` to collect distinct names into an array.
    ![Array Agg Distinct Names Frisbee](screenshots/32_bq_query_array_agg_distinct_names_frisbee.PNG)

33. **Array Aggregation with `LIMIT 1`:** Ran `ARRAY_AGG(DISTINCT v2ProductName LIMIT 1)` for `'GGOEGAAX0098'`, returning a single deduplicated name (`7" Dog Frisbee`).
    ![Array Agg Limit 1 Frisbee](screenshots/33_bq_query_array_agg_limit_1_frisbee.PNG)

34. **`INNER JOIN` Returns `1,090` SKUs:** Joined `all_sessions_raw` and `products` on SKU, returning `1 - 50 of 1090` matched SKUs.
    ![Inner Join Distinct SKU 1090](screenshots/34_bq_query_inner_join_distinct_sku_1090.PNG)

35. **Inner Join Record Count Verified:** Confirmed `1,090` records were returned rather than all `1,909` website SKUs.
    ![Quiz Q9 Inner Join 1090 Records](screenshots/35_quiz_q9_inner_join_1090_records.PNG)

36. **Comparing `website_SKU` and `inventory_SKU`:** Projected both SKU columns in the `INNER JOIN`, showing `1 - 50 of 1090` rows.
    ![Inner Join Website Vs Inventory SKU](screenshots/36_bq_query_inner_join_website_vs_inventory_sku.PNG)

37. **`LEFT JOIN` Retains All `1,909` SKUs:** Used `LEFT JOIN` from `website` to `inventory`, returning `1 - 50 of 1909` rows with `null` where inventory SKUs are absent.
    ![Left Join 1909 With Nulls](screenshots/37_bq_query_left_join_1909_with_nulls.PNG)

38. **Null Inventory SKUs Question Verified:** Confirmed `True`—many inventory SKU values are `NULL` after a `LEFT JOIN`.
    ![Quiz Q10 Many Inventory SKUs Null True](screenshots/38_quiz_q10_many_inventory_skus_null_true.PNG)

39. **Filtering `819` SKUs Missing from Inventory:** Added `WHERE inventory.SKU IS NULL` to the `LEFT JOIN`, returning `1 - 50 of 819` SKUs.
    ![Left Join Where Inventory Null 819](screenshots/39_bq_query_left_join_where_inventory_null_819.PNG)

40. **Verifying Missing SKU in `products`:** Queried `products` for `SKU = 'GGOEGATJ060517'`, displaying *There is no data to display.*
    ![Verify Missing SKU No Data](screenshots/40_bq_query_verify_missing_sku_no_data.PNG)

41. **Missing Inventory SKUs Reason Verified:** Completed the multiple-choice question on why SKUs can be absent from warehouse inventory.
    ![Quiz Q11 Missing Inventory SKUs Digital](screenshots/41_quiz_q11_missing_inventory_skus_digital.PNG)

42. **`RIGHT JOIN` Finds `2` SKUs Missing from Website:** Ran `RIGHT JOIN` with `WHERE website.productSKU IS NULL`, returning `2` rows (`GGADFBSBKS42347` and `GGOBJGOWUSG69402`).
    ![Right Join Where Website Null 2](screenshots/42_bq_query_right_join_where_website_null_2.PNG)

43. **Inspecting the `2` Inventory-Only Products:** Added `inventory.*`, showing `PC gaming speakers` and `USB wired soundbar - in store o...`.
    ![Right Join Inventory Star Speakers](screenshots/43_bq_query_right_join_inventory_star_speakers.PNG)

44. **`FULL JOIN` Finds `821` Unmatched SKUs:** Ran `FULL JOIN` with `WHERE website.productSKU IS NULL OR inventory.SKU IS NULL`, returning `1 - 50 of 821` SKUs (`819 + 2`).
    ![Full Join Unmatched SKUs 821](screenshots/44_bq_query_full_join_unmatched_skus_821.PNG)

45. **Creating `ecommerce.site_wide_promotion`:** Executed `CREATE OR REPLACE TABLE ecommerce.site_wide_promotion AS SELECT .05 AS discount;`.
    ![Create Table Site Wide Promotion](screenshots/45_bq_query_create_table_site_wide_promotion.PNG)

46. **`CROSS JOIN` on Clearance (`82` Rows):** Cross-joined `ecommerce.site_wide_promotion` on `v2ProductCategory LIKE '%Clearance%'`, returning `1 - 50 of 82` rows.
    ![Cross Join Clearance 82](screenshots/46_bq_query_cross_join_clearance_82.PNG)

47. **Clearance Product Count Verified:** Confirmed `82` products are on clearance.
    ![Quiz Q12 Clearance Products 82](screenshots/47_quiz_q12_clearance_products_82.PNG)

48. **Inserting Additional Discount Rows:** Inserted `.04` and `.03` into `ecommerce.site_wide_promotion` (*This statement added 2 rows to site_wide_promotion.*).
    ![Insert Discounts 04 And 03](screenshots/48_bq_query_insert_discounts_04_and_03.PNG)

49. **Confirming `3` Promotion Rows:** Checked the `discount` (`FLOAT`) schema and queried `site_wide_promotion`, returning `3` rows (`0.05`, `0.04`, `0.03`).
    ![Schema And Select Discount 3 Rows](screenshots/49_bq_schema_and_select_discount_3_rows.PNG)

50. **Selecting Discounts from `ecommerce.site_wide_promotion`:** Verified the `3` discount values (`0.04`, `0.03`, `0.05`) in the table.
    ![Select Discount Ecommerce Table](screenshots/50_bq_query_select_discount_ecommerce_table.PNG)

51. **`CROSS JOIN` Expands Clearance to `246` Rows:** Re-ran the `CROSS JOIN` on clearance items, returning `1 - 50 of 246` rows (`82 x 3`).
    ![Cross Join Clearance 246 Rows](screenshots/51_bq_query_cross_join_clearance_246_rows.PNG)

52. **Inspecting Single SKU Multiplication (`3` Rows):** Filtered by `productSKU = 'GGOEGOLC013299'`, showing `3` rows (`0.03`, `0.05`, `0.04`) for the same SKU.
    ![Cross Join SKU GGOEGOLC013299 3 Rows](screenshots/52_bq_query_cross_join_sku_ggoegolc013299_3_rows.PNG)

53. **Task 8 Verified:** Completed **Join pitfall solution** (*Success: Join pitfall solution*).
    ![Task 8 Join Pitfall Solution Verified](screenshots/53_task8_join_pitfall_solution_verified.PNG)

54. **Lab Completed (`Score: 100 / 100`):** Finished **Troubleshooting and Solving Data Join Pitfalls** (`GSP412`) with **Score: 100 / 100** (`14m left`).
    ![Lab Completed GSP412 Score 100](screenshots/54_lab_completed_gsp412_score_100.PNG)
