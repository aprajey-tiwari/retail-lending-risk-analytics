# Data Quality and ETL Framework

## Architecture

Source CSV -> Raw -> Staging -> Analytics

## Data Quality Controls

- Source-to-target record count reconciliation
- Identifier uniqueness and completeness checks
- Binary target variable validation
- Missing income and dependent information
- Age plausibility checks
- Credit utilization anomaly flags
- Debt ratio review flags
- Historical delinquency count anomaly checks
- Negative financial value and count checks

## Treatment Strategy

Critical identifier and target exceptions are excluded
from the analytical population.

Missing financial information is preserved as NULL.

Potential anomalies are flagged for investigation rather
than automatically deleted or treated as confirmed errors.

## Data Quality Classification

PASS: No configured exception flags.

REVIEW: One or more missing information or anomaly flags.

CRITICAL: Missing identifier or invalid target.

## Analytics Layer

Standardized reporting attributes include:

- Credit utilization bands
- Monthly income bands
- Debt ratio bands
- Historical delinquency segments
- Outcome classification

## Pipeline Controls

The SQL pipeline supports repeatable local batch processing,
with reconciliation across raw, staging and analytics layers.

The pipeline validates record counts and analytical
identifier uniqueness.

## Limitations

Review thresholds are illustrative analytical rules,
not actual lending institution policies.

The pipeline does not implement distributed processing,
real-time streaming or production orchestration.

Unusual values are not automatically assumed to be errors.



## Verified Data Quality Results

The SQL-based ETL pipeline successfully processed
150,000 customer credit records.

| Metric | Result |
|---|---:|
| Raw records | 150,000 |
| Staging records | 150,000 |
| Analytics records | 150,000 |
| Unique customer identifiers | 150,000 |
| Records passing configured checks | 110,284 |
| Records requiring review | 39,716 |
| Critical exceptions | 0 |
| Reconciliation variance | 0 |

### Key Data Quality Findings

- Missing monthly income: 29,731 records (19.82%)
- Debt ratio review: 35,137 records (23.42%)
- Missing dependents: 3,924 records (2.62%)
- Utilization review: 3,321 records (2.21%)
- Historical DPD anomalies: 269 records
- Age review: 14 records

### Statistical Findings

- Median monthly income: 5,400
- Average monthly income: 6,670.22
- P95 monthly income: 14,587.60
- P99 monthly income: 25,000

The difference between mean and median income,
combined with extreme maximum values, indicates
a right-skewed income distribution.

### Outcome Reconciliation

The original serious delinquency population of
10,026 records and portfolio event rate of 6.68%
were preserved throughout the ETL process.

All non-critical records were retained to avoid
unnecessary population exclusions and potential
selection bias.

Exception categories may overlap. Review flags
represent potential issues requiring investigation,
not confirmed source-system errors.
