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
