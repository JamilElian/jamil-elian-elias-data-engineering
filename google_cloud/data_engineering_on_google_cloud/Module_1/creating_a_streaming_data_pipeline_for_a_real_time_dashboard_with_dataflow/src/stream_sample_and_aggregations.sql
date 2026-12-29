-- 1. Sample streaming records loaded into BigQuery
SELECT *
FROM taxirides.realtime
LIMIT 10;

-- 2. Calculate per-minute aggregations on the stream for reporting
WITH streaming_data AS (
  SELECT
    timestamp,
    TIMESTAMP_TRUNC(timestamp, HOUR, 'UTC') AS hour,
    TIMESTAMP_TRUNC(timestamp, MINUTE, 'UTC') AS minute,
    TIMESTAMP_TRUNC(timestamp, SECOND, 'UTC') AS second,
    ride_id,
    latitude,
    longitude,
    meter_reading,
    ride_status,
    passenger_count
  FROM taxirides.realtime
  ORDER BY timestamp DESC
  LIMIT 1000
)
SELECT
  ROW_NUMBER() OVER() AS dashboard_sort,
  minute,
  COUNT(DISTINCT ride_id) AS total_rides,
  SUM(meter_reading) AS total_revenue,
  SUM(passenger_count) AS total_passengers
FROM streaming_data
GROUP BY minute, timestamp;