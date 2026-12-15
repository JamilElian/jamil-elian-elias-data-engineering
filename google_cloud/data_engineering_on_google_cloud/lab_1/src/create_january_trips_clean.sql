#standardSQL
CREATE OR REPLACE TABLE
  nyctaxi.january_trips_clean AS
SELECT
  *
FROM
  nyctaxi.2018trips
WHERE
  EXTRACT(YEAR FROM pickup_datetime) = 2018
  AND EXTRACT(MONTH FROM pickup_datetime) = 1
  AND trip_distance > 0
  AND fare_amount > 0
  AND dropoff_datetime >= pickup_datetime
QUALIFY
  ROW_NUMBER() OVER (
    PARTITION BY
      vendor_id,
      pickup_datetime,
      dropoff_datetime,
      passenger_count,
      trip_distance,
      fare_amount
    ORDER BY
      pickup_datetime
  ) = 1;
