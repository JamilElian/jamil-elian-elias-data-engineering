#standardSQL
SELECT
  table_name,
  ordinal_position,
  column_name,
  data_type,
  is_nullable
FROM
  nyctaxi.INFORMATION_SCHEMA.COLUMNS
WHERE
  table_name IN ('2018trips', 'january_trips', 'january_trips_clean')
ORDER BY
  table_name,
  ordinal_position;
