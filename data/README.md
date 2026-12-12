
# Data Source & Data Management

## Dataset

- Dataset: Give Me Some Credit
- Source: https://www.kaggle.com/competitions/GiveMeSomeCredit/data
- Original file: cs-training.csv
- Expected records: 150,000
- Domain: Consumer Credit Risk

## Target Variable

SeriousDlqin2yrs

- 0: No serious delinquency event within the outcome window
- 1: Serious delinquency event within the outcome window

## Data Management

The original dataset is retained locally without modification.

All analytical transformations, data quality controls,
risk segmentation and strategy backtesting are implemented
through PostgreSQL.

## Reporting Datasets

| Dataset | Purpose |
|---|---|
| bi_customer_risk.csv | Customer-level risk analytics and portfolio segmentation |
| bi_strategy_summary.csv | Aggregated credit strategy performance |
| bi_experiment_summary.csv | Aggregated champion-challenger performance |

## Data Governance & Redistribution

The original dataset and customer-level analytical extracts
are excluded from the public GitHub repository as a
precaution against unauthorised redistribution.

Aggregate analytical outputs are intended for educational
and portfolio demonstration purposes, subject to the
original dataset usage terms.

## Reproduction Instructions

1. Obtain cs-training.csv from the original Kaggle source.
2. Create the data/raw/ directory if required.
3. Place the original dataset inside data/raw/.
4. Configure the local PostgreSQL environment.
5. Update environment-specific file paths where required.
6. Execute the SQL scripts in their documented sequence.
7. Regenerate the analytical reporting datasets.

## Disclaimer

The dataset does not represent the author's employer or
any actual institutional portfolio managed by the author.

The analysis is intended for educational demonstration
and is not a production credit decisioning system.
