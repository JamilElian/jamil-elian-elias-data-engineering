-- Count the total number of approved loan records loaded into BigQuery
SELECT count(*) AS total_records
FROM `loan_data.approved_loans`;

-- Retrieve 10 sample rows to confirm that every record has status set to Approved
SELECT *
FROM `loan_data.approved_loans`
LIMIT 10;
