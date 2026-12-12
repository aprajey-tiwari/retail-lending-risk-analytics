-- =====================================================
-- PHASE 02: Source Data Ingestion
-- SOURCE: Give Me Some Credit - cs-training.csv
-- EXPECTED RECORDS: 150,000
-- =====================================================

-- Reset the raw table before a full reload.
-- Run only when intentionally reloading the source.

TRUNCATE TABLE raw.customer_credit;

-- Bulk import source CSV

COPY raw.customer_credit (
    customer_id,
    serious_delinquency,
    revolving_utilization,
    age,
    dpd_30_59_count,
    debt_ratio,
    monthly_income,
    open_credit_lines,
    dpd_90_plus_count,
    real_estate_loans,
    dpd_60_89_count,
    number_of_dependents
)
FROM 'C:/DATA ANALYSIS/retail-lending-risk-analytics/data/raw/cs-training.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    DELIMITER ',',
    NULL 'NA'
);

-- Verify imported record count

SELECT COUNT(*) AS total_records
FROM raw.customer_credit;

-- Preview source records

SELECT *
FROM raw.customer_credit
LIMIT 10;




--Record count reconciliation
SELECT
    150000 AS expected_records,
    COUNT(*) AS imported_records,
    COUNT(*) - 150000 AS variance,
    CASE
        WHEN COUNT(*) = 150000 THEN 'PASS'
        ELSE 'FAIL'
    END AS reconciliation_status
FROM raw.customer_credit;




--Customer identifier integrity
SELECT
    COUNT(*) AS total_records,
    COUNT(customer_id) AS non_null_ids,
    COUNT(DISTINCT customer_id) AS unique_ids,
    COUNT(customer_id)- COUNT(DISTINCT customer_id) AS duplicate_ids,
    COUNT(*) - COUNT(customer_id) AS missing_ids
FROM raw.customer_credit;




--Target variable distribution
SELECT
    serious_delinquency,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),2) AS population_pct
FROM raw.customer_credit
GROUP BY serious_delinquency
ORDER BY serious_delinquency;
