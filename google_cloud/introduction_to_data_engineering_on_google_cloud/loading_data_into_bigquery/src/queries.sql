-- 1. List the top 5 most expensive trips in 2018 by fare_amount
#standardSQL
SELECT
  *
FROM
  nyctaxi.2018trips
ORDER BY
  fare_amount DESC
LIMIT 5;

-- 2. Create a derived table containing only January 2018 trips using DDL (CTAS)
#standardSQL
CREATE TABLE
  nyctaxi.january_trips AS
SELECT
  *
FROM
  nyctaxi.2018trips
WHERE
  EXTRACT(Month FROM pickup_datetime) = 1;

-- 3. Find the longest distance traveled in January 2018
#standardSQL
SELECT
  *
FROM
  nyctaxi.january_trips
ORDER BY
  trip_distance DESC
LIMIT 1;