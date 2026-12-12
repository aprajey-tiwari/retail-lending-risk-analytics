
# Retail Lending Risk Intelligence

### Credit Risk Analytics | Portfolio Monitoring | Credit Strategy Optimisation

![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Database-336791?logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced_Analytics-24364B)
![Tableau](https://img.shields.io/badge/Tableau-Business_Intelligence-E97627?logo=tableau&logoColor=white)
![Domain](https://img.shields.io/badge/Domain-Credit_Risk-147D72)
![Records](https://img.shields.io/badge/Portfolio-150K_Customers-42678B)
![Strategy](https://img.shields.io/badge/Analytics-Credit_Strategy-795548)

---

## 1. Project Overview

An end-to-end retail lending risk analytics project designed to evaluate credit portfolio performance, identify high-risk customer segments, assess data quality, and simulate alternative credit decision strategies.

The project integrates PostgreSQL-based ETL processing, quantitative risk analytics, rule-based credit risk scoring, credit strategy backtesting, champion–challenger simulation, statistical experimentation, and executive-level Tableau reporting.

It demonstrates how historical borrower-level data can be transformed into actionable risk intelligence to support portfolio monitoring, credit policy evaluation, operational risk controls, and data-driven lending decisions.

### Project Highlights

- Analysed 150,000 historical borrower-level records.
- Developed a multi-layer PostgreSQL data pipeline with reconciliation controls.
- Implemented advanced SQL-based quantitative risk analytics.
- Developed illustrative rule-based credit risk scoring and segmentation.
- Evaluated four alternative credit decision strategies.
- Conducted retrospective champion–challenger strategy simulation.
- Developed a comprehensive executive risk intelligence dashboard using Tableau.

### Dashboard Preview

![Retail Lending Risk Intelligence Dashboard](output/dashboard/retail_lending_risk_intelligence_dashboard.png)

The dashboard consolidates portfolio risk indicators, borrower segmentation, data quality controls, multivariate risk analysis, strategy performance, and executive recommendations.

---

## 2. Business Context & Objectives

Retail lending institutions must balance credit risk exposure, customer retention, data reliability, and operational review capacity while making lending decisions.

Risk analytics and credit strategy teams require reliable analytical frameworks to identify emerging risk concentrations, evaluate borrower characteristics, and assess the effectiveness of alternative credit policies.

This project addresses the following business questions:

- What is the overall historical bad rate of the retail credit portfolio?
- Which borrower characteristics are associated with elevated credit risk?
- How do credit utilisation and historical delinquency interact?
- How does data quality relate to observed portfolio risk?
- Which customers require manual review or exception handling?
- How do alternative credit policy thresholds affect bad capture, flagged precision, and customer retention?
- Can a challenger strategy improve historical risk identification relative to a control strategy?
- What operational and customer retention trade-offs arise from stricter credit risk thresholds?

### Target Business Stakeholders

- Credit Risk Management
- Portfolio Risk Analytics
- Credit Policy & Strategy
- Risk Analytics & Decision Science
- Business Intelligence & MIS
- Data Management & Technology
- Senior Management

---

## 3. Portfolio Snapshot

| Key Performance Indicator | Value |
|---|---:|
| Total Customers | 150,000 |
| Historical Bad Customers | 10,026 |
| Portfolio Bad Rate | 6.68% |
| Data Quality Review Rate | 26.48% |
| Risk Scoring Coverage | 77.16% |
| Manual Review Rate | 22.84% |
| Critical Data Quality Exceptions | 0 |
| Record Reconciliation Variance | 0 |

![Portfolio Overview](output/dashboard/01_portfolio_overview.png)

Data quality review and risk scoring eligibility represent different analytical controls. A record requiring data quality review is not necessarily excluded from risk scoring.

---

## 4. Dataset

The project uses the historical Give Me Some Credit dataset, containing 150,000 borrower-level observations.

**Source:** [Give Me Some Credit — Kaggle](https://www.kaggle.com/competitions/GiveMeSomeCredit/data)

**Original File:** `cs-training.csv`

**Domain:** Consumer Credit Risk & Retail Lending

### Dataset Attributes

| Attribute | Business Interpretation |
|---|---|
| SeriousDlqin2yrs | Serious delinquency outcome within a two-year window |
| RevolvingUtilizationOfUnsecuredLines | Revolving unsecured credit utilisation |
| age | Borrower age |
| NumberOfTime30-59DaysPastDueNotWorse | Historical 30–59 DPD frequency |
| DebtRatio | Reported borrower debt ratio |
| MonthlyIncome | Reported monthly income |
| NumberOfOpenCreditLinesAndLoans | Number of open credit facilities |
| NumberOfTimes90DaysLate | Historical 90+ DPD frequency |
| NumberRealEstateLoansOrLines | Real estate credit facilities |
| NumberOfTime60-89DaysPastDueNotWorse | Historical 60–89 DPD frequency |
| NumberOfDependents | Number of borrower dependents |

### Target Variable

`SeriousDlqin2yrs`

- **0:** No serious delinquency event within the outcome window.
- **1:** Serious delinquency event within the outcome window.

The dataset is used exclusively for educational and analytical demonstration purposes.

Refer to the [Data Source & Data Management Documentation](data/README.md) for dataset acquisition and reproduction instructions.

---

## 5. Technology Stack

| Technology | Application |
|---|---|
| PostgreSQL | Relational database and analytical processing |
| Advanced SQL | ETL, validation, statistical profiling, risk analytics and strategy evaluation |
| CSV | Source data and BI reporting datasets |
| Tableau | Interactive dashboards and executive risk reporting |
| GitHub | Technical documentation and portfolio presentation |
| Markdown | Business and technical documentation |

### Advanced SQL Techniques

- Common Table Expressions (CTEs)
- Window Functions
- Conditional Aggregation
- CASE-based Business Logic
- CROSS JOIN and LATERAL JOIN
- Statistical Percentile Analysis
- DENSE_RANK and ROW_NUMBER
- Aggregate FILTER Clauses
- NULL Handling and Division-by-Zero Controls
- Reusable Analytical Views
- Deterministic Hash-Based Experiment Allocation
- SQL-Based Statistical Testing

---

## 6. End-to-End Analytical Architecture

```mermaid
flowchart TD
    A[Historical Credit Dataset] --> B[PostgreSQL Raw Layer]
    B --> C[Staging and Data Quality Validation]
    C --> D[Analytics Layer]
    D --> E[Portfolio Risk Segmentation]
    D --> F[Rule-Based Risk Scoring]
    F --> G[Credit Strategy Backtesting]
    F --> H[Champion-Challenger Simulation]
    H --> I[Statistical Baseline Assessment]
    E --> J[BI Reporting Datasets]
    G --> J
    I --> J
    J --> K[Tableau Risk Intelligence Dashboard]
    K --> L[Executive Insights and Recommendations]
```

### Data Processing Layers

| Layer | Function |
|---|---|
| Raw | Preserve original source records |
| Staging | Apply data quality checks and exception flags |
| Analytics | Create standardised risk segments and reporting attributes |
| Risk Scoring | Generate illustrative risk scores and risk tiers |
| Strategy | Evaluate alternative credit decision thresholds |
| Experimentation | Simulate control and treatment strategies |
| Reporting | Generate analytical datasets for Tableau |

The analytical workflow separates source data, validation, risk assessment, strategy evaluation, and reporting to improve transparency and reproducibility.

---

## 7. Data Quality & Risk Controls

Data quality assessment is integrated into the analytical workflow before relying on borrower information for risk assessment.

### Data Quality Framework

- Source-to-target record count reconciliation
- Customer identifier completeness and uniqueness checks
- Binary target variable validation
- Missing monthly income assessment
- Missing dependent information assessment
- Borrower age plausibility checks
- Credit utilisation anomaly identification
- Debt ratio review flags
- Historical delinquency count anomaly checks
- Negative financial value and count checks
- Risk scoring eligibility assessment
- Manual review and exception classification

### Data Quality Classification

| Classification | Treatment |
|---|---|
| PASS | No configured data quality exception flags |
| REVIEW | Missing information or potential anomalies requiring investigation |
| CRITICAL | Missing identifier or invalid target; excluded from analytics |

Potential anomalies are flagged for investigation rather than automatically treated as confirmed source-system errors.

### ETL Reconciliation Results

| Metric | Result |
|---|---:|
| Raw Records | 150,000 |
| Staging Records | 150,000 |
| Analytics Records | 150,000 |
| Unique Customer Identifiers | 150,000 |
| Records Passing Configured Checks | 110,284 |
| Records Requiring Review | 39,716 |
| Critical Exceptions | 0 |
| Reconciliation Variance | 0 |

### Key Data Quality Exceptions

| Exception | Records |
|---|---:|
| Debt Ratio Review | 35,137 |
| Missing Monthly Income | 29,731 |
| Missing Dependents | 3,924 |
| Credit Utilisation Review | 3,321 |
| Historical DPD Anomalies | 269 |
| Age Review | 14 |

Exception categories may overlap and should not be added together to determine the total review population.

### Statistical Data Profiling

| Metric | Result |
|---|---:|
| Median Monthly Income | 5,400 |
| Average Monthly Income | 6,670.22 |
| P95 Monthly Income | 14,587.60 |
| P99 Monthly Income | 25,000 |

The difference between mean and median income, combined with extreme values, indicates a right-skewed income distribution.

### Data Quality Impact on Credit Risk

| Data Quality Status | Observed Bad Rate |
|---|---:|
| Review | 8.66% |
| Pass | 5.97% |

Customers classified for data quality review exhibit a bad rate approximately 2.69 percentage points higher than customers passing the configured data quality checks.

This association highlights the importance of exception management and data reliability in credit risk assessment.

### Supporting Documentation

- [Business Requirements Document](docs/business_requirements.md)
- [Data Quality & ETL Framework](docs/data_quality_rules.md)

---

## 8. Credit Portfolio Risk Analytics

The portfolio is evaluated across multiple borrower characteristics to identify risk concentration and variations in historical bad rates.

### Analytical Dimensions

- Credit utilisation bands
- Historical delinquency segments
- Rule-based risk tiers
- Monthly income bands
- Debt ratio bands
- Data quality classification

![Credit Risk Segmentation](output/dashboard/02_credit_risk_segmentation.png)

### Key Findings

| Risk Segment | Observed Bad Rate |
|---|---:|
| Above-Limit Credit Utilisation | 37.25% |
| Very High Credit Utilisation | 19.40% |
| Historical 90+ DPD | 41.21% |
| Historical 60–89 DPD | 25.50% |
| Very High Risk Tier | 44.23% |
| Low Risk Tier | 2.25% |
| Debt Ratio Above 100% | 11.80% |
| Unknown / Anomalous Delinquency | 54.65% |

The results demonstrate substantial differences in historical credit performance across borrower segments, supporting differentiated risk assessment and review strategies.

### Risk Metrics Evaluated

| Metric | Calculation |
|---|---|
| Portfolio Bad Rate | Total bad customers / Total customers |
| Segment Bad Rate | Segment bad customers / Segment customers |
| Population Share | Segment customers / Total customers |
| Bad Contribution | Segment bad customers / Total bad customers |
| Risk Lift | Segment bad rate / Portfolio bad rate |
| Bad Rate Variance | Segment bad rate minus portfolio bad rate |

These metrics distinguish between the probability of observing a historical adverse outcome within a segment and the segment's contribution to overall portfolio risk.

### Illustrative Rule-Based Risk Scoring

The scoring framework combines three borrower risk dimensions.

| Risk Dimension | Maximum Points |
|---|---:|
| Historical Delinquency | 4 |
| Revolving Credit Utilisation | 3 |
| Debt Ratio | 2 |
| Total Possible Score | 9 |

### Risk Tier Classification

| Risk Score | Risk Tier |
|---|---|
| 0–2 | Low |
| 3–4 | Moderate |
| 5–6 | High |
| 7–9 | Very High |
| Not Scorable | Manual Review |

Customers with specified anomalous or uncertain scoring attributes are routed to manual review rather than assigned an artificially low risk score.

The scoring framework is illustrative and is not a statistically calibrated probability-of-default model.

---

## 9. Multivariate Risk Analysis

A multivariate risk heatmap evaluates the interaction between revolving credit utilisation and historical delinquency.

![Multivariate Risk Heatmap](output/dashboard/03_multivariate_risk_heatmap.png)

### Key Risk Concentrations

| Credit Utilisation | Historical Delinquency | Bad Rate |
|---|---|---:|
| Low | No Historical DPD | 1.22% |
| Moderate | 60–89 DPD | 20.48% |
| High | 90+ DPD | 42.87% |
| Very High | 90+ DPD | 44.70% |
| Above Limit | 90+ DPD | 59.82% |

Borrowers combining above-limit utilisation with historical 90+ DPD exhibit a bad rate of 59.82%, approximately nine times the overall portfolio bad rate.

This analysis demonstrates the value of evaluating interacting risk characteristics rather than relying exclusively on individual borrower attributes.

The SQL-based multivariate analysis applies a minimum segment population of 100 observations to reduce the influence of very small customer groups.

Segment-level sample sizes, data quality exceptions, and potential confounding factors should also be considered before translating these observations into credit policy decisions.

---

## 10. Credit Strategy Backtesting

Four alternative rule-based credit strategies are evaluated to understand the relationship between historical risk identification and customer retention.

### Strategy Design

| Strategy | Score Threshold | Decision Approach |
|---|---:|---|
| Baseline | 10 | No score-based flagging |
| Conservative | 7 | Flag very high-risk customers |
| Balanced | 5 | Flag high and very high-risk customers |
| Aggressive | 3 | Flag moderate, high and very high-risk customers |

Customers without valid risk scores remain subject to manual review under all four strategies.

The baseline threshold of 10 exceeds the maximum possible risk score of 9 and therefore represents a no-score-based-flagging benchmark.

### Strategy Performance

| Strategy | Bad Capture | Flagged Precision | Flagged Rate | Retained Bad Rate | Retention Rate |
|---|---:|---:|---:|---:|---:|
| Baseline | 0.00% | N/A | 0.00% | 6.21% | 77.16% |
| Conservative | 14.63% | 44.23% | 2.21% | 5.09% | 74.95% |
| Balanced | 31.75% | 31.48% | 6.74% | 3.79% | 70.42% |
| Aggressive | 52.32% | 17.67% | 19.79% | 2.25% | 57.38% |

![Credit Strategy Evaluation](output/dashboard/04_credit_strategy_evaluation.png)

### Strategy Evaluation Metrics

| Metric | Definition |
|---|---|
| Bad Capture Rate | Flagged bad customers / Total historical bad customers |
| Flagged Precision | Flagged bad customers / Total flagged customers |
| Flagged Rate | Flagged customers / Total customers |
| Non-Event Flag Rate | Flagged non-event customers / Total non-event customers |
| Retained Bad Rate | Retained bad customers / Total retained customers |
| Retention Rate | Retained customers / Total customers |
| Manual Review Rate | Manual review customers / Total customers |

### Risk–Retention Trade-off

The Balanced strategy is identified as a candidate for further evaluation because it achieves:

- 31.75% historical bad capture
- 31.48% flagged precision
- 70.42% customer retention
- 3.79% retained bad rate

Compared with the baseline strategy, the Balanced strategy produces a retained bad rate that is 2.42 percentage points lower, while reducing simulated customer retention by 6.74 percentage points.

The Aggressive strategy achieves greater historical risk capture but introduces a materially larger customer retention trade-off.

The preferred strategy would ultimately depend on institutional risk appetite, expected financial losses, customer economics, and operational capacity.

These results represent retrospective policy simulations rather than demonstrated reductions in actual future credit losses.

---

## 11. Champion–Challenger Simulation

A simulated control-versus-treatment comparison evaluates alternative credit risk strategies using historical borrower outcomes.

### Experiment Design

| Component | Methodology |
|---|---|
| Eligible Population | Customers with valid risk scores |
| Allocation Method | Deterministic MD5 hash-based ordering |
| Group Allocation | Approximately 50:50 |
| Control Strategy | Conservative threshold of 7 |
| Treatment Strategy | Balanced threshold of 5 |
| Evaluation Method | Historical outcome comparison |
| Baseline Assessment | Two-proportion Z-test |

### Experimentation Workflow

```mermaid
flowchart TD
    A[Scoring Eligible Customers] --> B[Reproducible Hash-Based Allocation]
    B --> C[Control Group]
    B --> D[Treatment Group]
    C --> E[Score Threshold 7]
    D --> F[Score Threshold 5]
    E --> G[Historical Strategy Outcomes]
    F --> H[Historical Strategy Outcomes]
    G --> I[Comparative Performance Assessment]
    H --> I
    I --> J[Risk and Operational Trade-off Evaluation]
```

### Statistical Baseline Assessment

A two-proportion Z-test is implemented in PostgreSQL to assess whether the historical bad rates of the allocated control and treatment groups differ significantly.

The test uses:

- Null hypothesis: Equal historical bad proportions across both groups.
- Alternative hypothesis: Different historical bad proportions.
- Significance level: 5%.
- Two-sided critical Z-value: ±1.96.

The baseline assessment is intended to identify material historical outcome imbalance before comparing the simulated strategy decisions.

A non-significant result does not prove that the groups are identical or balanced across every borrower characteristic.

### Simulated Strategy Performance

| Performance Metric | Control | Treatment | Change |
|---|---:|---:|---:|
| Bad Capture Rate | 19.76% | 44.81% | +25.05 pp |
| Flagged Rate | 2.84% | 8.78% | +5.94 pp |
| Retained Bad Rate | 5.04% | 3.82% | -1.22 pp |

The treatment strategy demonstrates higher historical bad capture and a lower retained bad rate, accompanied by an increase in the flagged population.

These results support further investigation of the challenger strategy, subject to independent validation, operational capacity assessment, and financial impact analysis.

The experiment uses scoring-eligible customers, whereas the overall strategy evaluation includes the complete analytical population. Consequently, the denominators and performance metrics are not directly interchangeable.

### Experimentation Limitations

- The analysis uses previously observed historical outcomes.
- The baseline Z-test evaluates historical group differences, not the causal impact of a credit strategy.
- The simulated policy decisions do not alter the original borrower outcomes.
- Lower retained bad rates do not establish a reduction in actual future delinquency.
- A live controlled experiment or independent prospective validation would be required to evaluate causal effectiveness.

---

## 12. Executive Insights & Recommendations

![Executive Insights](output/dashboard/05_executive_insights.png)

### Risk Concentration

Prioritise further assessment of customers combining high credit utilisation with severe historical delinquency.

### Data Quality Governance

Maintain dedicated exception handling and manual review processes for customers with incomplete or anomalous information.

### Credit Policy Evaluation

Evaluate the Balanced strategy as a potential candidate for further validation, considering historical risk capture, customer retention, and operational workload.

### Challenger Assessment

Investigate the challenger strategy's improved historical bad capture while assessing additional review workload and potential customer impact.

### Operational Risk Management

Monitor manual review volumes and scoring coverage to ensure that stricter credit decision thresholds do not create unsustainable operational requirements.

### Ongoing Portfolio Monitoring

Establish monitoring for:

- Portfolio bad rates
- Risk-tier performance
- Segment-level risk concentration
- Scoring coverage
- Data quality exceptions
- Manual review volumes
- Strategy effectiveness
- Customer retention and non-event flagging

### Financial Impact Assessment

Before implementing any proposed strategy, evaluate expected credit losses, customer profitability, operational costs, and opportunity costs associated with flagging non-event customers.

These financial assessments are recommended future validation activities and are outside the current dataset scope.

---

## 13. Repository Structure

```text
retail-lending-risk-analytics/
│
├── data/
│   ├── README.md
│   └── processed/
│       └── reporting/
│           ├── bi_experiment_summary.csv
│           └── bi_strategy_summary.csv
│
├── docs/
│   ├── business_requirements.md
│   └── data_quality_rules.md
│
├── sql/
│   ├── 01_database_setup.sql
│   ├── 02_data_ingestion.sql
│   ├── 03_etl_data_quality.sql
│   ├── 04_risk_analytics.sql
│   └── 05_strategy_backtesting.sql
│
├── output/
│   └── dashboard/
│       ├── 01_portfolio_overview.png
│       ├── 02_credit_risk_segmentation.png
│       ├── 03_multivariate_risk_heatmap.png
│       ├── 04_credit_strategy_evaluation.png
│       ├── 05_executive_insights.png
│       └── retail_lending_risk_intelligence_dashboard.png
│
├── .gitignore
└── README.md
```

### Data Availability & Governance

Raw source data, borrower-level analytical extracts, and packaged Tableau workbooks containing underlying data are excluded from the public repository as a precaution against unauthorised data redistribution.

The complete local project environment additionally contains:

- `data/raw/cs-training.csv`
- `data/processed/reporting/bi_customer_risk.csv`
- `tableau/retail_lending_risk_intelligence.twbx`

Analytical datasets can be regenerated locally using the documented PostgreSQL workflow.

Aggregate analytical outputs are intended for educational and portfolio demonstration purposes, subject to the original dataset usage terms.

Refer to the [Data Source & Data Management Documentation](data/README.md) for further information.

---

## 14. SQL Implementation & Reproducibility

### SQL Scripts

| Script | Purpose |
|---|---|
| [01_database_setup.sql](sql/01_database_setup.sql) | Database and structural setup |
| [02_data_ingestion.sql](sql/02_data_ingestion.sql) | Historical dataset ingestion |
| [03_etl_data_quality.sql](sql/03_etl_data_quality.sql) | Data transformation, statistical profiling, quality assessment and reconciliation |
| [04_risk_analytics.sql](sql/04_risk_analytics.sql) | Quantitative risk analytics, multivariate segmentation and rule-based scoring |
| [05_strategy_backtesting.sql](sql/05_strategy_backtesting.sql) | Credit strategy evaluation, backtesting and champion–challenger simulation |

### Reporting Datasets

| Dataset | Application |
|---|---|
| bi_customer_risk.csv | Customer-level portfolio analytics and risk segmentation; generated locally |
| bi_strategy_summary.csv | Aggregated credit strategy performance |
| bi_experiment_summary.csv | Aggregated champion–challenger performance |

### Reproducing the Project

1. Obtain the original dataset from Kaggle.
2. Create the `data/raw/` directory and place `cs-training.csv` inside it.
3. Configure a local PostgreSQL environment.
4. Review the database setup and ingestion scripts.
5. Update environment-specific file paths where required.
6. Execute the SQL scripts in their numbered sequence.
7. Generate the BI reporting datasets from the analytical views and strategy summary queries.
8. Recreate the Tableau reporting views using the generated datasets and dashboard screenshots as visual references.

### Analytical Validation

The documented ETL reconciliation confirms:

- 150,000 source records.
- 150,000 staging records.
- 150,000 analytical records.
- 150,000 unique analytical customer identifiers.
- Zero critical exceptions.
- Zero record reconciliation variance.
- Preservation of 10,026 historical serious delinquency events.

---

## 15. Skills Demonstrated

### Credit Risk & Financial Analytics

- Retail credit portfolio monitoring
- Consumer credit risk assessment
- Historical delinquency analysis
- Credit risk segmentation
- Risk concentration assessment
- Quantitative risk analytics
- Rule-based risk scoring
- Credit policy threshold evaluation
- Credit strategy backtesting
- Risk–retention trade-off analysis
- Risk lift and bad capture analysis
- Credit decision strategy evaluation

### Statistical Analysis & Experimentation

- Descriptive statistical analysis
- Percentile-based data profiling
- Multivariate risk segmentation
- Historical outcome analysis
- Reproducible experimental allocation
- Control-versus-treatment comparison
- Two-proportion Z-testing
- Champion–challenger strategy simulation
- Statistical interpretation and limitations

### Data Analytics & Governance

- Advanced SQL analytical processing
- Relational database management
- Multi-layer ETL architecture
- Data transformation and standardisation
- Data quality assessment
- Data reconciliation
- Exception identification
- Analytical dataset preparation
- Risk KPI development
- Data governance awareness

### Business Intelligence & Decision Support

- Tableau dashboard development
- Executive risk reporting
- Management information systems
- Analytical data visualisation
- Translating analytical findings into business recommendations
- Evaluating risk and operational trade-offs
- Executive-level risk communication
- Structured business and technical documentation

---

## 16. Limitations & Disclaimer

- The analysis uses a historical consumer credit dataset obtained from Kaggle.
- The dataset does not represent the author's employer or any institutional portfolio managed by the author.
- Risk scoring is rule-based and is not a calibrated probability-of-default model.
- Credit strategies are retrospectively simulated.
- Observed relationships do not establish causality.
- Strategy performance is evaluated using historical outcomes and does not establish prospective predictive performance.
- Customer retention represents simulated strategy outcomes rather than actual lending approvals.
- Champion–challenger evaluation represents retrospective simulation rather than a live controlled lending experiment.
- Loan balances, origination dates, and periodic repayment snapshots are unavailable; therefore, exposure-weighted NPA, vintage analysis, and monthly roll-rate analysis are outside the project scope.
- Expected credit losses and financial profitability impacts have not been quantified.
- The data pipeline demonstrates a repeatable local batch ETL workflow rather than a production-grade distributed data engineering system.
- Production deployment would require independent validation, out-of-time testing, fairness assessment, regulatory review, financial impact evaluation, and appropriate governance approvals.

This project is an independent analytical portfolio demonstration and is not a production credit decisioning system.

---

## Author

**Aprajey Tiwari**

Credit Risk Analytics | Financial Analytics | Portfolio Monitoring | Credit Strategy | Data Analytics

[GitHub Profile](https://github.com/aprajey-tiwari) · [Tableau Public Profile](https://public.tableau.com/app/profile/aprajey.tiwari)
