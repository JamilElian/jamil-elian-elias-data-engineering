-- Verify initial backfill and ongoing CDC replicated rows in BigQuery
SELECT *
FROM test.example_table
ORDER BY id;