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
