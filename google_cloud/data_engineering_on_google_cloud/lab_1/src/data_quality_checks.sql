#standardSQL
-- 1. Anomaly and boundary checks across nyctaxi.2018trips
SELECT
  COUNT(*) AS total_rows,
  COUNTIF(trip_distance <= 0) AS non_positive_distance,
  COUNTIF(fare_amount <= 0) AS non_positive_fare,
  COUNTIF(EXTRACT(YEAR FROM pickup_datetime) != 2018) AS pickup_outside_2018,
  COUNTIF(EXTRACT(YEAR FROM dropoff_datetime) != 2018) AS dropoff_outside_2018,
  COUNTIF(dropoff_datetime < pickup_datetime) AS dropoff_before_pickup
FROM
  nyctaxi.2018trips;

-- 2. Exact duplicate detection across all columns
WITH grouped_rows AS (
  SELECT
    COUNT(*) AS occurrences
  FROM
    nyctaxi.2018trips
  GROUP BY
    ALL
)
SELECT
  COUNTIF(occurrences > 1) AS distinct_duplicated_groups,
  COALESCE(SUM(IF(occurrences > 1, occurrences - 1, 0)), 0) AS redundant_rows
FROM
  grouped_rows;
