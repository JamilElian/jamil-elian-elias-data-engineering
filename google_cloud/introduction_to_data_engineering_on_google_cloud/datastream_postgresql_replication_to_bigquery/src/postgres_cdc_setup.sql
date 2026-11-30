-- 1. Create schema, sample table, set replica identity, and load initial snapshot records
CREATE SCHEMA IF NOT EXISTS test;

CREATE TABLE IF NOT EXISTS test.example_table (
    id SERIAL PRIMARY KEY,
    text_col VARCHAR(50),
    int_col INT,
    date_col TIMESTAMP
);

ALTER TABLE test.example_table REPLICA IDENTITY DEFAULT;

INSERT INTO test.example_table (text_col, int_col, date_col) VALUES
    ('hello', 0, '2020-01-01 00:00:00'),
    ('goodbye', 1, NULL),
    ('name', -987, NOW()),
    ('other', 2786, '2021-01-01 00:00:00');

-- 2. Configure PostgreSQL publication, user replication privileges, and logical replication slot
CREATE PUBLICATION test_publication FOR ALL TABLES;
ALTER USER POSTGRES WITH REPLICATION;
SELECT PG_CREATE_LOGICAL_REPLICATION_SLOT('test_replication', 'pgoutput');

-- 3. Apply DML changes (INSERT, UPDATE, DELETE) to test real-time CDC replication
INSERT INTO test.example_table (text_col, int_col, date_col) VALUES
    ('abc', 0, '2022-10-01 00:00:00'),
    ('def', 1, NULL),
    ('ghi', -987, NOW());

UPDATE test.example_table SET int_col = int_col * 2;

DELETE FROM test.example_table WHERE text_col = 'abc';