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
# schema: https://support.google.com/analytics/answer/3437719?hl=es-ES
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