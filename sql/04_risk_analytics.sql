-- =====================================================
-- PHASE 04: ADVANCED SQL AND QUANTITATIVE RISK ANALYTICS
-- =====================================================

-- RA01: Portfolio risk baseline

SELECT
    COUNT(*) AS total_customers,

    SUM(serious_delinquency)
        AS bad_customers,

    COUNT(*) - SUM(serious_delinquency)
        AS non_event_customers,

    ROUND(
        100.0 * AVG(serious_delinquency), 2
    ) AS portfolio_bad_rate_pct,

    ROUND(
        AVG(monthly_income), 2
    ) AS avg_monthly_income,

    ROUND(
        PERCENTILE_CONT(0.50)
        WITHIN GROUP (ORDER BY monthly_income)::NUMERIC,
        2
    ) AS median_monthly_income,

    ROUND(
        100.0 * AVG(missing_income_flag), 2
    ) AS missing_income_pct,

    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE dq_status = 'REVIEW'
        ) / COUNT(*), 2
    ) AS dq_review_pct

FROM analytics.customer_risk;



-- RA02: Multidimensional risk segmentation

WITH segment_data AS (

    SELECT
        c.customer_id,
        c.serious_delinquency,
        s.risk_dimension,
        s.risk_segment

    FROM analytics.customer_risk AS c

    CROSS JOIN LATERAL (

        VALUES
            ('Credit Utilization', c.utilization_band),
            ('Monthly Income', c.income_band),
            ('Debt Ratio', c.debt_ratio_band),
            ('Historical Delinquency', c.delinquency_segment),
            ('Data Quality', c.dq_status::TEXT)

    ) AS s(risk_dimension, risk_segment)

),

segment_metrics AS (

    SELECT
        risk_dimension,
        risk_segment,
        COUNT(*) AS customer_count,
        SUM(serious_delinquency) AS bad_count

    FROM segment_data

    GROUP BY
        risk_dimension,
        risk_segment

)

SELECT
    risk_dimension,
    risk_segment,
    customer_count,
    bad_count,

    ROUND(
        100.0 * bad_count /
        NULLIF(customer_count, 0), 2
    ) AS bad_rate_pct,

    ROUND(
        100.0 * customer_count /
        SUM(customer_count) OVER (
            PARTITION BY risk_dimension
        ), 2
    ) AS population_share_pct,

    ROUND(
        100.0 * bad_count /
        NULLIF(
            SUM(bad_count) OVER (
                PARTITION BY risk_dimension
            ), 0
        ), 2
    ) AS bad_contribution_pct

FROM segment_metrics

ORDER BY
    risk_dimension,
    bad_rate_pct DESC;




-- RA03: Credit utilization risk concentration

WITH portfolio AS (

    SELECT
        COUNT(*) AS total_customers,
        SUM(serious_delinquency) AS total_bad,
        AVG(serious_delinquency) AS portfolio_bad_rate

    FROM analytics.customer_risk

),

segments AS (

    SELECT
        utilization_band,
        COUNT(*) AS customers,
        SUM(serious_delinquency) AS bad_customers,
        AVG(serious_delinquency) AS segment_bad_rate

    FROM analytics.customer_risk

    GROUP BY utilization_band

)

SELECT
    s.utilization_band,
    s.customers,
    s.bad_customers,

    ROUND(
        100.0 * s.segment_bad_rate, 2
    ) AS bad_rate_pct,

    ROUND(
        100.0 * s.customers /
        p.total_customers, 2
    ) AS population_share_pct,

    ROUND(
        100.0 * s.bad_customers /
        NULLIF(p.total_bad, 0), 2
    ) AS bad_contribution_pct,

    ROUND(
        s.segment_bad_rate /
        NULLIF(p.portfolio_bad_rate, 0), 2
    ) AS risk_lift,

    ROUND(
        100.0 * (
            s.segment_bad_rate - p.portfolio_bad_rate
        ), 2
    ) AS bad_rate_variance_pp,

    DENSE_RANK() OVER (
        ORDER BY s.segment_bad_rate DESC
    ) AS risk_rank

FROM segments AS s

CROSS JOIN portfolio AS p

ORDER BY risk_rank;




-- RA04: Multivariate risk pattern discovery

WITH combined_segments AS (

    SELECT
        utilization_band,
        delinquency_segment,

        COUNT(*) AS customer_count,

        SUM(serious_delinquency)
            AS bad_count,

        AVG(serious_delinquency)
            AS bad_rate

    FROM analytics.customer_risk

    GROUP BY
        utilization_band,
        delinquency_segment

    HAVING COUNT(*) >= 100

),

portfolio AS (

    SELECT
        AVG(serious_delinquency)
            AS portfolio_bad_rate

    FROM analytics.customer_risk

)

SELECT
    c.utilization_band,
    c.delinquency_segment,
    c.customer_count,
    c.bad_count,

    ROUND(
        100.0 * c.bad_rate, 2
    ) AS bad_rate_pct,

    ROUND(
        c.bad_rate /
        NULLIF(p.portfolio_bad_rate, 0), 2
    ) AS risk_lift,

    DENSE_RANK() OVER (
        ORDER BY c.bad_rate DESC
    ) AS risk_rank

FROM combined_segments AS c

CROSS JOIN portfolio AS p

ORDER BY
    risk_rank,
    customer_count DESC;




-- RA05: Illustrative rule-based risk scoring

CREATE OR REPLACE VIEW analytics.customer_risk_scored AS

WITH scoring AS (

    SELECT
        c.*,

        CASE
            WHEN delinquency_segment = '04. Historical 90+ DPD'
            THEN 4

            WHEN delinquency_segment = '03. Historical 60-89 DPD'
            THEN 3

            WHEN delinquency_segment = '02. Historical 30-59 DPD'
            THEN 2

            ELSE 0
        END AS dpd_points,

        CASE
            WHEN revolving_utilization > 0.90 THEN 3
            WHEN revolving_utilization > 0.60 THEN 2
            WHEN revolving_utilization > 0.30 THEN 1
            ELSE 0
        END AS utilization_points,

        CASE
            WHEN debt_ratio_band = '04. Above 100%'
            THEN 2

            WHEN debt_ratio_band = '03. High'
            THEN 1

            ELSE 0
        END AS debt_points

    FROM analytics.customer_risk AS c

),

total_score AS (

    SELECT
        *,

        CASE
            WHEN delinquency_segment = 'Unknown / Anomaly'
              OR utilization_band = 'Unknown'
              OR utilization_review_flag = 1
              OR debt_ratio_band = 'Uncertain'
            THEN NULL

            ELSE dpd_points
               + utilization_points
               + debt_points

        END AS risk_score

    FROM scoring

)

SELECT
    *,

    CASE
        WHEN risk_score IS NULL THEN '05. Manual Review'
        WHEN risk_score >= 7 THEN '04. Very High'
        WHEN risk_score >= 5 THEN '03. High'
        WHEN risk_score >= 3 THEN '02. Moderate'
        ELSE '01. Low'
    END AS risk_tier

FROM total_score;


-- RA06: Risk score performance profiling

SELECT
    risk_tier,

    COUNT(*) AS customer_count,

    SUM(serious_delinquency)
        AS bad_count,

    ROUND(
        100.0 * AVG(serious_delinquency), 2
    ) AS observed_bad_rate_pct,

    ROUND(
        AVG(risk_score), 2
    ) AS avg_risk_score,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (), 2
    ) AS population_share_pct

FROM analytics.customer_risk_scored

GROUP BY risk_tier
ORDER BY risk_tier;




-- RA07: Missing financial information and risk

SELECT

    CASE
        WHEN missing_income_flag = 1
        THEN 'Income Missing'
        ELSE 'Income Available'
    END AS income_status,

    COUNT(*) AS customer_count,

    SUM(serious_delinquency)
        AS bad_count,

    ROUND(
        100.0 * AVG(serious_delinquency), 2
    ) AS bad_rate_pct,

    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (), 2
    ) AS population_share_pct

FROM analytics.customer_risk

GROUP BY income_status
ORDER BY bad_rate_pct DESC;




-- RA08: Data quality impact on risk reporting

SELECT
    dq_status,

    COUNT(*) AS customer_count,

    SUM(serious_delinquency)
        AS bad_count,

    ROUND(
        100.0 * AVG(serious_delinquency), 2
    ) AS bad_rate_pct,

    ROUND(
        100.0 * SUM(serious_delinquency) /
        NULLIF(
            SUM(SUM(serious_delinquency)) OVER (), 0
        ), 2
    ) AS bad_contribution_pct

FROM analytics.customer_risk

GROUP BY dq_status
ORDER BY bad_rate_pct DESC;