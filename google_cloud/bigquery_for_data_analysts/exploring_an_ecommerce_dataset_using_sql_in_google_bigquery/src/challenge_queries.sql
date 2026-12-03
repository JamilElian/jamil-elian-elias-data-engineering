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