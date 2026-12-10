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
