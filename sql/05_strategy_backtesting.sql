-- =====================================================
-- PHASE 05: RISK STRATEGY EVALUATION AND EXPERIMENTATION
-- =====================================================

-- SE01: Retrospective strategy evaluation

CREATE OR REPLACE VIEW analytics.strategy_evaluation AS

SELECT
    c.customer_id,
    c.serious_delinquency,
    c.risk_score,
    c.risk_tier,

    s.strategy_name,
    s.score_threshold,

    CASE
        WHEN c.risk_score IS NULL
        THEN 'MANUAL REVIEW'

        WHEN c.risk_score >= s.score_threshold
        THEN 'FLAGGED'

        ELSE 'RETAINED'
    END AS strategy_decision

FROM analytics.customer_risk_scored AS c

CROSS JOIN (

    VALUES
        ('S00. Baseline', 10),
        ('S01. Conservative', 7),
        ('S02. Balanced', 5),
        ('S03. Aggressive', 3)

) AS s(strategy_name, score_threshold);




-- SE02: Strategy decision distribution

SELECT
    strategy_name,
    strategy_decision,

    COUNT(*) AS customer_count,

    SUM(serious_delinquency)
        AS bad_count,

    ROUND(
        100.0 * AVG(serious_delinquency), 2
    ) AS bad_rate_pct,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (
            PARTITION BY strategy_name
        ), 2
    ) AS population_share_pct

FROM analytics.strategy_evaluation

GROUP BY
    strategy_name,
    strategy_decision

ORDER BY
    strategy_name,
    strategy_decision;






-- SE03: Strategy performance and trade-off analysis

WITH strategy_metrics AS (

    SELECT
        strategy_name,

        COUNT(*) AS total_customers,

        SUM(serious_delinquency) AS total_bad,

        COUNT(*) FILTER (
            WHERE strategy_decision = 'FLAGGED'
        ) AS flagged_customers,

        COUNT(*) FILTER (
            WHERE strategy_decision = 'FLAGGED'
              AND serious_delinquency = 1
        ) AS flagged_bad,

        COUNT(*) FILTER (
            WHERE strategy_decision = 'FLAGGED'
              AND serious_delinquency = 0
        ) AS flagged_non_event,

        COUNT(*) FILTER (
            WHERE strategy_decision = 'RETAINED'
        ) AS retained_customers,

        COUNT(*) FILTER (
            WHERE strategy_decision = 'RETAINED'
              AND serious_delinquency = 1
        ) AS retained_bad,

        COUNT(*) FILTER (
            WHERE strategy_decision = 'MANUAL REVIEW'
        ) AS manual_review_customers

    FROM analytics.strategy_evaluation

    GROUP BY strategy_name

)

SELECT
    strategy_name,
    total_customers,
    flagged_customers,
    flagged_bad,
    flagged_non_event,
    retained_customers,
    manual_review_customers,

    ROUND(
        100.0 * flagged_customers /
        total_customers, 2
    ) AS flagged_population_pct,

    ROUND(
        100.0 * flagged_bad /
        NULLIF(total_bad, 0), 2
    ) AS bad_capture_pct,

    ROUND(
        100.0 * flagged_bad /
        NULLIF(flagged_customers, 0), 2
    ) AS flagged_bad_rate_pct,

    ROUND(
        100.0 * flagged_non_event /
        NULLIF(total_customers - total_bad, 0), 2
    ) AS non_event_flag_pct,

    ROUND(
        100.0 * retained_bad /
        NULLIF(retained_customers, 0), 2
    ) AS retained_bad_rate_pct,

    ROUND(
        100.0 * manual_review_customers /
        total_customers, 2
    ) AS manual_review_pct

FROM strategy_metrics

ORDER BY strategy_name;





-- SE04: Reproducible A/B experiment allocation

CREATE OR REPLACE VIEW analytics.ab_test_population AS

WITH eligible_population AS (

    SELECT
        customer_id,
        serious_delinquency,
        risk_score,
        risk_tier,
        monthly_income,
        revolving_utilization

    FROM analytics.customer_risk_scored

    WHERE risk_score IS NOT NULL

),

randomized_population AS (

    SELECT
        *,

        ROW_NUMBER() OVER (

            ORDER BY MD5(
                customer_id::TEXT || '_experiment_v1'
            ),

            customer_id

        ) AS random_sequence

    FROM eligible_population

),

assigned_population AS (

    SELECT
        *,

        CASE
            WHEN MOD(random_sequence, 2) = 0
            THEN 'A. Control'

            ELSE 'B. Treatment'
        END AS experiment_group

    FROM randomized_population

)

SELECT
    *,

    CASE
        WHEN experiment_group = 'A. Control'
          AND risk_score >= 7
        THEN 'FLAGGED'

        WHEN experiment_group = 'B. Treatment'
          AND risk_score >= 5
        THEN 'FLAGGED'

        ELSE 'RETAINED'
    END AS simulated_decision

FROM assigned_population;





-- SE05: A/B experiment baseline balance

SELECT
    experiment_group,

    COUNT(*) AS customer_count,

    SUM(serious_delinquency)
        AS historical_bad_count,

    ROUND(
        100.0 * AVG(serious_delinquency), 2
    ) AS historical_bad_rate_pct,

    ROUND(
        AVG(risk_score), 4
    ) AS avg_risk_score,

    ROUND(
        AVG(monthly_income), 2
    ) AS avg_monthly_income,

    ROUND(
        AVG(revolving_utilization), 4
    ) AS avg_utilization

FROM analytics.ab_test_population

GROUP BY experiment_group

ORDER BY experiment_group;




-- SE06: Two-proportion Z-test for baseline balance

WITH group_metrics AS (

    SELECT

        COUNT(*) FILTER (
            WHERE experiment_group = 'A. Control'
        ) AS n_a,

        COUNT(*) FILTER (
            WHERE experiment_group = 'B. Treatment'
        ) AS n_b,

        SUM(serious_delinquency) FILTER (
            WHERE experiment_group = 'A. Control'
        ) AS bad_a,

        SUM(serious_delinquency) FILTER (
            WHERE experiment_group = 'B. Treatment'
        ) AS bad_b

    FROM analytics.ab_test_population

),

proportions AS (

    SELECT
        *,

        bad_a::NUMERIC /
        NULLIF(n_a, 0) AS p_a,

        bad_b::NUMERIC /
        NULLIF(n_b, 0) AS p_b,

        (bad_a + bad_b)::NUMERIC /
        NULLIF(n_a + n_b, 0) AS pooled_p

    FROM group_metrics

),

standard_error AS (

    SELECT
        *,

        SQRT(
            pooled_p * (1 - pooled_p) *
            (
                1.0 / NULLIF(n_a, 0)
                +
                1.0 / NULLIF(n_b, 0)
            )
        ) AS se

    FROM proportions

),

test_statistic AS (

    SELECT
        *,

        (p_b - p_a) /
        NULLIF(se, 0) AS z_score

    FROM standard_error

)

SELECT
    n_a,
    n_b,
    bad_a,
    bad_b,

    ROUND(100 * p_a, 4)
        AS control_bad_rate_pct,

    ROUND(100 * p_b, 4)
        AS treatment_bad_rate_pct,

    ROUND(100 * (p_b - p_a), 4)
        AS difference_pp,

    ROUND(z_score, 4) AS z_statistic,

    1.96 AS critical_z_value,

    CASE

        WHEN z_score IS NULL
        THEN 'TEST NOT EVALUABLE'

        WHEN ABS(z_score) >= 1.96
        THEN 'SIGNIFICANT BASELINE DIFFERENCE'

        ELSE 'NO SIGNIFICANT BASELINE DIFFERENCE'

    END AS statistical_result

FROM test_statistic;






-- SE07: Simulated A/B policy comparison

SELECT
    experiment_group,
    simulated_decision,

    COUNT(*) AS customer_count,

    SUM(serious_delinquency)
        AS historical_bad_count,

    ROUND(
        100.0 * AVG(serious_delinquency), 2
    ) AS historical_bad_rate_pct,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (
            PARTITION BY experiment_group
        ), 2
    ) AS group_population_pct

FROM analytics.ab_test_population

GROUP BY
    experiment_group,
    simulated_decision

ORDER BY
    experiment_group,
    simulated_decision;





-- =====================================================
-- PHASE 06: BUSINESS INTELLIGENCE AND RISK REPORTING
-- =====================================================

-- BI01: Customer-level reporting view

CREATE OR REPLACE VIEW analytics.bi_customer_risk AS

SELECT
    customer_id,
    serious_delinquency,
    monthly_income,
    revolving_utilization,
    utilization_band,
    income_band,
    debt_ratio_band,
    delinquency_segment,
    missing_income_flag,
    dq_status,
    risk_score,
    risk_tier,

    CASE
        WHEN risk_score IS NULL THEN 0
        ELSE 1
    END AS scoring_coverage_flag,

    CASE
        WHEN dq_status = 'REVIEW' THEN 1
        ELSE 0
    END AS dq_review_flag

FROM analytics.customer_risk_scored;





-- BI02: Strategy-level reporting view

CREATE OR REPLACE VIEW analytics.bi_strategy_summary AS

SELECT
    strategy_name,
    MAX(score_threshold) AS score_threshold,

    COUNT(*) AS total_customers,

    SUM(serious_delinquency) AS total_bad,

    COUNT(*) FILTER (
        WHERE strategy_decision = 'FLAGGED'
    ) AS flagged_customers,

    COUNT(*) FILTER (
        WHERE strategy_decision = 'FLAGGED'
          AND serious_delinquency = 1
    ) AS flagged_bad,

    COUNT(*) FILTER (
        WHERE strategy_decision = 'FLAGGED'
          AND serious_delinquency = 0
    ) AS flagged_non_event,

    COUNT(*) FILTER (
        WHERE strategy_decision = 'RETAINED'
    ) AS retained_customers,

    COUNT(*) FILTER (
        WHERE strategy_decision = 'RETAINED'
          AND serious_delinquency = 1
    ) AS retained_bad,

    COUNT(*) FILTER (
        WHERE strategy_decision = 'MANUAL REVIEW'
    ) AS manual_review_customers

FROM analytics.strategy_evaluation

GROUP BY strategy_name;






-- BI03: Experimental group reporting view

CREATE OR REPLACE VIEW analytics.bi_experiment_summary AS

SELECT
    experiment_group,
    simulated_decision,

    COUNT(*) AS customer_count,

    SUM(serious_delinquency)
        AS historical_bad_count,

    AVG(risk_score)
        AS avg_risk_score,

    AVG(monthly_income)
        AS avg_monthly_income

FROM analytics.ab_test_population

GROUP BY
    experiment_group,
    simulated_decision;





-- BI04: Validate reporting datasets

SELECT
    'Customer Risk' AS reporting_dataset,
    COUNT(*) AS record_count
FROM analytics.bi_customer_risk

UNION ALL

SELECT
    'Strategy Summary',
    COUNT(*)
FROM analytics.bi_strategy_summary

UNION ALL

SELECT
    'Experiment Summary',
    COUNT(*)
FROM analytics.bi_experiment_summary;







-- BI05: Customer reporting reconciliation

SELECT
    COUNT(*) AS total_customers,

    COUNT(DISTINCT customer_id)
        AS unique_customers,

    SUM(serious_delinquency)
        AS total_bad,

    ROUND(
        100.0 * AVG(serious_delinquency), 2
    ) AS bad_rate_pct,

    ROUND(
        100.0 * AVG(dq_review_flag), 2
    ) AS dq_review_pct,

    ROUND(
        100.0 * AVG(scoring_coverage_flag), 2
    ) AS scoring_coverage_pct

FROM analytics.bi_customer_risk;