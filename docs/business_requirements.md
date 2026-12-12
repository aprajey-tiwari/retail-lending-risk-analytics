
# Business Requirements Document

## 1. Project Overview

Project: Retail Lending Risk Intelligence

Domain: Retail Lending, Consumer Credit Risk,
Portfolio Analytics & Credit Strategy

Tools: PostgreSQL, SQL, CSV and Tableau

## 2. Business Problem

Retail lending institutions require reliable customer credit
data to monitor portfolio quality, identify high-risk borrower
segments and support data-driven credit strategy decisions.

This project simulates a corporate risk analytics workflow
through SQL-based data management, quantitative risk analysis,
credit strategy evaluation and executive reporting.

## 3. Business Objectives

- Develop a repeatable SQL-based ETL pipeline.
- Validate and reconcile customer credit records.
- Identify data quality exceptions and anomalies.
- Analyse serious delinquency across borrower segments.
- Identify interacting credit risk characteristics.
- Develop illustrative rule-based risk segmentation.
- Evaluate risk scoring eligibility and manual review requirements.
- Evaluate alternative credit decision thresholds.
- Analyse risk capture and customer retention trade-offs.
- Compare control and treatment strategy performance.
- Deliver executive-level risk intelligence through Tableau.

## 4. Key Stakeholders

- Credit Risk Management
- Portfolio Risk Analytics
- Risk Analytics and Business Intelligence
- Credit Policy and Strategy
- Data Management and Technology
- Senior Management

## 5. Key Performance Indicators

### Portfolio Risk

- Total customer records
- Serious delinquency count
- Portfolio bad rate
- Segment-level bad rate
- Risk tier performance

### Data Quality and Operational Controls

- Data quality review rate
- Risk scoring coverage
- Manual review rate
- Source-to-target reconciliation variance

### Credit Strategy Performance

- Bad capture rate
- Flagged precision
- Flagged rate
- Retained bad rate
- Customer retention rate
- Control-versus-treatment performance

## 6. Analytical Deliverables

- Multi-layer PostgreSQL data pipeline
- Data quality and reconciliation controls
- SQL-based portfolio risk analytics
- Rule-based risk scoring and segmentation
- Multivariate credit risk analysis
- Historical credit strategy backtesting
- Risk-retention trade-off analysis
- Champion-challenger strategy simulation
- BI-ready analytical reporting datasets
- Interactive Tableau risk intelligence dashboard
- Executive findings and strategic recommendations

## 7. Scope and Limitations

The project uses historical consumer credit data and does
not represent any financial institution's actual portfolio.

Historical policy backtesting is observational and does
not establish causal effects.

Champion-challenger analysis represents a retrospective
strategy simulation rather than a live controlled experiment.

Rule-based risk scores are illustrative and are not
calibrated probability-of-default estimates.

Loan balances, origination dates and monthly repayment
snapshots are unavailable. Therefore, exposure-weighted NPA,
monthly roll rates and vintage analysis are outside scope.

The project demonstrates a local batch ETL workflow rather
than a production-grade distributed data engineering system.

Production implementation would require independent
validation, out-of-time testing, financial impact analysis,
fairness assessment and appropriate governance approvals.
