-- Verify the view and materialized table created in the BigQuery 'dataform' dataset
SELECT *
FROM `qwiklabs-gcp-04-a12beabb5add.dataform.quickstart-source`
ORDER BY fruit;

SELECT *
FROM `qwiklabs-gcp-04-a12beabb5add.dataform.quickstart-table`
ORDER BY fruit;