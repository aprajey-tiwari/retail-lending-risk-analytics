-- =====================================================
-- PHASE 03: ETL PIPELINE AND DATA QUALITY
-- =====================================================

-- DQ01: Missing value profiling

SELECT
    COUNT(*) AS total_records,

    COUNT(*) - COUNT(customer_id)
        AS missing_customer_id,

    COUNT(*) - COUNT(serious_delinquency)
        AS missing_target,

    COUNT(*) - COUNT(revolving_utilization)
        AS missing_utilization,

    COUNT(*) - COUNT(age)
        AS missing_age,

    COUNT(*) - COUNT(debt_ratio)
        AS missing_debt_ratio,

    COUNT(*) - COUNT(monthly_income)
        AS missing_income,

    COUNT(*) - COUNT(number_of_dependents)
        AS missing_dependents

FROM raw.customer_credit;



-- DQ02: Numerical data profiling

SELECT
    MIN(age) AS min_age,
    MAX(age) AS max_age,

    MIN(monthly_income) AS min_income,
    MAX(monthly_income) AS max_income,
    ROUND(AVG(monthly_income), 2) AS avg_income,

    MIN(revolving_utilization) AS min_utilization,
    MAX(revolving_utilization) AS max_utilization,

    MIN(debt_ratio) AS min_debt_ratio,
    MAX(debt_ratio) AS max_debt_ratio,

    MAX(dpd_30_59_count) AS max_dpd_30_59,
    MAX(dpd_60_89_count) AS max_dpd_60_89,
    MAX(dpd_90_plus_count) AS max_dpd_90_plus

FROM raw.customer_credit;




-- DQ03: Statistical profiling using percentiles

SELECT
    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY monthly_income)::NUMERIC,
        2
    ) AS median_income,

    ROUND(
        PERCENTILE_CONT(0.95)
        WITHIN GROUP (ORDER BY monthly_income)::NUMERIC,
        2
    ) AS income_p95,

    ROUND(
        PERCENTILE_CONT(0.99)
        WITHIN GROUP (ORDER BY monthly_income)::NUMERIC,
        2
    ) AS income_p99,

    ROUND(
        PERCENTILE_CONT(0.99)
        WITHIN GROUP (ORDER BY revolving_utilization)::NUMERIC,
        4
    ) AS utilization_p99,

    ROUND(
        PERCENTILE_CONT(0.99)
        WITHIN GROUP (ORDER BY debt_ratio)::NUMERIC,
        4
    ) AS debt_ratio_p99

FROM raw.customer_credit;





-- =====================================================
-- ETL01: CREATE VALIDATED STAGING LAYER
-- =====================================================

DROP VIEW IF EXISTS analytics.ab_test_population;

DROP VIEW IF EXISTS analytics.strategy_evaluation;

DROP VIEW IF EXISTS analytics.customer_risk_scored;

DROP VIEW IF EXISTS analytics.customer_risk;

DROP TABLE IF EXISTS staging.customer_credit_clean;

CREATE TABLE staging.customer_credit_clean AS

SELECT
    r.*,

    -- Critical data quality checks

    CASE
        WHEN customer_id IS NULL
        THEN 1 ELSE 0
    END AS missing_id_flag,

    CASE
        WHEN serious_delinquency IS NULL
          OR serious_delinquency NOT IN (0, 1)
        THEN 1 ELSE 0
    END AS invalid_target_flag,

    -- Missing information checks

    CASE
        WHEN monthly_income IS NULL
        THEN 1 ELSE 0
    END AS missing_income_flag,

    CASE
        WHEN number_of_dependents IS NULL
        THEN 1 ELSE 0
    END AS missing_dependents_flag,

    -- Potential anomaly checks

    CASE
        WHEN age IS NULL OR age NOT BETWEEN 18 AND 100
        THEN 1 ELSE 0
    END AS age_review_flag,

    CASE
        WHEN revolving_utilization > 1
          OR revolving_utilization < 0
        THEN 1 ELSE 0
    END AS utilization_review_flag,

    CASE
        WHEN debt_ratio > 1 OR debt_ratio < 0
        THEN 1 ELSE 0
    END AS debt_ratio_review_flag,

    CASE
        WHEN dpd_30_59_count IN (96, 98)
          OR dpd_60_89_count IN (96, 98)
          OR dpd_90_plus_count IN (96, 98)
        THEN 1 ELSE 0
    END AS dpd_anomaly_flag,

    CASE
        WHEN monthly_income < 0
          OR open_credit_lines < 0
          OR real_estate_loans < 0
          OR number_of_dependents < 0
          OR dpd_30_59_count < 0
          OR dpd_60_89_count < 0
          OR dpd_90_plus_count < 0
        THEN 1 ELSE 0
    END AS negative_value_flag

FROM raw.customer_credit AS r;


-- ETL02: Assign overall data quality status

ALTER TABLE staging.customer_credit_clean
ADD COLUMN dq_status VARCHAR(20);

UPDATE staging.customer_credit_clean

SET dq_status = CASE

    WHEN missing_id_flag = 1
      OR invalid_target_flag = 1
    THEN 'CRITICAL'

    WHEN missing_income_flag = 1
      OR missing_dependents_flag = 1
      OR age_review_flag = 1
      OR utilization_review_flag = 1
      OR debt_ratio_review_flag = 1
      OR dpd_anomaly_flag = 1
      OR negative_value_flag = 1
    THEN 'REVIEW'

    ELSE 'PASS'

END;


-- ETL03: Verify staging records

SELECT COUNT(*) AS staging_records
FROM staging.customer_credit_clean;

SELECT *
FROM staging.customer_credit_clean
LIMIT 10;



-- DQ04: Data quality management summary

SELECT
    dq_status,
    COUNT(*) AS record_count,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (),
        2
    ) AS population_pct

FROM staging.customer_credit_clean

GROUP BY dq_status
ORDER BY record_count DESC;




-- DQ05: Data quality exception MIS

SELECT
    COUNT(*) AS total_records,

    SUM(missing_income_flag)
        AS missing_income_records,

    SUM(missing_dependents_flag)
        AS missing_dependents_records,

    SUM(age_review_flag)
        AS age_review_records,

    SUM(utilization_review_flag)
        AS utilization_review_records,

    SUM(debt_ratio_review_flag)
        AS debt_ratio_review_records,

    SUM(dpd_anomaly_flag)
        AS dpd_anomaly_records,

    SUM(negative_value_flag)
        AS negative_value_records,

    COUNT(*) FILTER (
        WHERE dq_status = 'CRITICAL'
    ) AS critical_records,

    COUNT(*) FILTER (
        WHERE dq_status = 'REVIEW'
    ) AS review_records,

    COUNT(*) FILTER (
        WHERE dq_status = 'PASS'
    ) AS passed_records

FROM staging.customer_credit_clean;




-- =====================================================
-- ETL04: CREATE REPORTING-READY ANALYTICS LAYER
-- =====================================================

CREATE OR REPLACE VIEW analytics.customer_risk AS

SELECT
    s.*,

    -- Credit utilization segmentation

    CASE
        WHEN revolving_utilization IS NULL
          OR revolving_utilization < 0
        THEN 'Unknown'

        WHEN revolving_utilization <= 0.30
        THEN '01. Low'

        WHEN revolving_utilization <= 0.60
        THEN '02. Moderate'

        WHEN revolving_utilization <= 0.90
        THEN '03. High'

        WHEN revolving_utilization <= 1
        THEN '04. Very High'

        ELSE '05. Above Limit'
    END AS utilization_band,

    -- Income segmentation

    CASE
        WHEN monthly_income IS NULL
          OR monthly_income < 0
        THEN 'Unknown'

        WHEN monthly_income < 3000
        THEN '01. Below 3000'

        WHEN monthly_income < 6000
        THEN '02. 3000-5999'

        WHEN monthly_income < 10000
        THEN '03. 6000-9999'

        ELSE '04. 10000+'
    END AS income_band,

    -- Debt ratio segmentation

    CASE
        WHEN debt_ratio IS NULL
          OR debt_ratio < 0
          OR monthly_income IS NULL
          OR monthly_income = 0
        THEN 'Uncertain'

        WHEN debt_ratio <= 0.30
        THEN '01. Low'

        WHEN debt_ratio <= 0.50
        THEN '02. Moderate'

        WHEN debt_ratio <= 1
        THEN '03. High'

        ELSE '04. Above 100%'
    END AS debt_ratio_band,

    -- Historical delinquency segmentation

    CASE
        WHEN dpd_anomaly_flag = 1
          OR dpd_30_59_count IS NULL
          OR dpd_60_89_count IS NULL
          OR dpd_90_plus_count IS NULL
          OR dpd_30_59_count < 0
          OR dpd_60_89_count < 0
          OR dpd_90_plus_count < 0
        THEN 'Unknown / Anomaly'

        WHEN dpd_90_plus_count > 0
        THEN '04. Historical 90+ DPD'

        WHEN dpd_60_89_count > 0
        THEN '03. Historical 60-89 DPD'

        WHEN dpd_30_59_count > 0
        THEN '02. Historical 30-59 DPD'

        ELSE '01. No Historical DPD'
    END AS delinquency_segment,

    -- Outcome label for reporting

    CASE
        WHEN serious_delinquency = 1
        THEN 'Serious Delinquency'

        ELSE 'Non-event'
    END AS outcome_label

FROM staging.customer_credit_clean AS s

WHERE dq_status <> 'CRITICAL';



-- ETL05: End-to-end pipeline reconciliation

WITH reconciliation AS (

    SELECT

        (SELECT COUNT(*)
         FROM raw.customer_credit)
            AS raw_records,

        (SELECT COUNT(*)
         FROM staging.customer_credit_clean)
            AS staging_records,

        (SELECT COUNT(*)
         FROM staging.customer_credit_clean
         WHERE dq_status = 'CRITICAL')
            AS critical_records,

        (SELECT COUNT(*)
         FROM analytics.customer_risk)
            AS analytics_records,

        (SELECT COUNT(DISTINCT customer_id)
         FROM analytics.customer_risk)
            AS unique_analytics_ids
)

SELECT
    *,

    raw_records - staging_records
        AS staging_variance,

    staging_records - critical_records
        - analytics_records
        AS analytics_variance,

    CASE
        WHEN raw_records = 150000
         AND raw_records = staging_records
         AND staging_records - critical_records
             = analytics_records
         AND analytics_records = unique_analytics_ids
        THEN 'PASS'

        ELSE 'FAIL'
    END AS pipeline_status

FROM reconciliation;



SELECT
    COUNT(*) AS total_records,

    SUM(serious_delinquency)
        AS serious_delinquency_count,

    ROUND(
        100.0 * AVG(serious_delinquency),
        2
    ) AS serious_delinquency_rate

FROM analytics.customer_risk;