-- Purpose: data quality checks to ensure processed data aligns with raw data before modeling.
-- Expected result: all missing/duplicate counts should be 0; raw vs baseline entity counts should match.

-- ============================================================
-- Load raw and processed datasets as temporary views
-- ============================================================

CREATE OR REPLACE TEMP VIEW raw_transactions AS
SELECT *
FROM read_csv_auto('../../source_datasets/transactions_train.csv');

CREATE OR REPLACE TEMP VIEW raw_customers AS
SELECT *
FROM read_csv_auto('../../source_datasets/customers.csv');

CREATE OR REPLACE TEMP VIEW raw_articles AS
SELECT *
FROM read_csv_auto('../../source_datasets/articles.csv');

CREATE OR REPLACE TEMP VIEW baseline_customers AS
SELECT *
FROM read_parquet('../baseline_datasets/baseline_customers.parquet');

CREATE OR REPLACE TEMP VIEW baseline_articles AS
SELECT *
FROM read_parquet('../baseline_datasets/baseline_articles.parquet');

CREATE OR REPLACE TEMP VIEW training_transactions AS
SELECT *
FROM read_parquet('../baseline_datasets/training_baseline_transactions.parquet');


-- ============================================================
-- Check 1a: All transaction customers exist in baseline_customers
-- Expected: 0 missing customers
-- ============================================================

SELECT COUNT(*) AS transaction_customers_missing_from_baseline
FROM (
    SELECT DISTINCT customer_id
    FROM raw_transactions
) transaction_customers
ANTI JOIN baseline_customers
USING (customer_id);


-- ============================================================
-- Check 1b: All transaction articles exist in baseline_articles
-- Expected: 0 missing articles
-- ============================================================

SELECT COUNT(*) AS transaction_articles_missing_from_baseline
FROM (
    SELECT DISTINCT article_id
    FROM raw_transactions
) transaction_articles
ANTI JOIN baseline_articles
USING (article_id);


-- ============================================================
-- Check 2a: Raw customer count equals baseline customer count
-- Expected: counts match; check_passed = true
-- ============================================================

WITH raw_count AS (
    SELECT COUNT(DISTINCT customer_id) AS n_raw_customers
    FROM raw_customers
),

baseline_count AS (
    SELECT COUNT(DISTINCT customer_id) AS n_baseline_customers
    FROM baseline_customers
)

SELECT
    n_raw_customers,
    n_baseline_customers,
    n_raw_customers = n_baseline_customers AS check_passed
FROM raw_count, baseline_count;


-- ============================================================
-- Check 2b: Raw article count equals baseline article count
-- Expected: counts match; check_passed = true
-- ============================================================

WITH raw_count AS (
    SELECT COUNT(DISTINCT article_id) AS n_raw_articles
    FROM raw_articles
),

baseline_count AS (
    SELECT COUNT(DISTINCT article_id) AS n_baseline_articles
    FROM baseline_articles
)

SELECT
    n_raw_articles,
    n_baseline_articles,
    n_raw_articles = n_baseline_articles AS check_passed
FROM raw_count, baseline_count;


-- ============================================================
-- Check 3a: No duplicate customer IDs in baseline_customers
-- Expected: no rows returned
-- ============================================================

SELECT
    customer_id,
    COUNT(*) AS row_count
FROM baseline_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- ============================================================
-- Check 3b: No duplicate article IDs in baseline_articles
-- Expected: no rows returned
-- ============================================================

SELECT
    article_id,
    COUNT(*) AS row_count
FROM baseline_articles
GROUP BY article_id
HAVING COUNT(*) > 1;


-- ============================================================
-- Check 4a: All training transaction customers exist in baseline_customers
-- Expected: 0 missing customers
-- ============================================================

SELECT COUNT(*) AS training_customers_missing_from_baseline
FROM (
    SELECT DISTINCT customer_id
    FROM training_transactions
) training_customers
ANTI JOIN baseline_customers
USING (customer_id);


-- ============================================================
-- Check 4b: All training transaction articles exist in baseline_articles
-- Expected: 0 missing articles
-- ============================================================

SELECT COUNT(*) AS training_articles_missing_from_baseline
FROM (
    SELECT DISTINCT article_id
    FROM training_transactions
) training_articles
ANTI JOIN baseline_articles
USING (article_id);