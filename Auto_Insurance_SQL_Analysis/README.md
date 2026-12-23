# Auto Insurance Portfolio & Claims Analysis (SQL)

## Project Overview

This project analyzes a relational auto insurance database using SQL Server SSMS. It covers premium and portfolio analysis, claim severity, risk segmentation, claim payments and data validation.

**Objectives**

- Organize five related tables into a relational database with primary and foreign keys.
- Query across multiple tables to summarize premiums, claims and payments.
- Segment results by coverage, state, vehicle, credit band and age.
- Validate the data by reconciling claim payments against recorded totals.
- Document findings, limitations and assumptions.

## Dataset

- SOURCE: https://www.kaggle.com/datasets/generaterealdata/synthetic-auto-insurance-claims/data

- License: https://creativecommons.org/licenses/by/4.0/

- Synthetic: YES

- Format: 5 csv files (one table per file)



# Database Schema

| Table | Rows | Primary key | Description |
|---|---|---|---|
| `Policyholders` | 30,000 | `policyholder_id` | One row per insured person (state, credit band, date of birth) |
| `Vehicles` | 37,000 | `vehicle_id` | One row per insured vehicle (make, model year, market value) |
| `Policies` | 37,000 | `policy_id` | Links a policyholder and vehicle to coverage, deductible and premium |
| `Claims` | 50,000 | `claim_id` | One row per claim (peril, status, amounts, dates) |
| `Claim_payments` | 38,843 | `payment_id` | One row per payment made toward a claim |

### Relationships

```mermaid
erDiagram
    Policyholders ||--o{ Policies : "policyholder_id"
    Vehicles      ||--o{ Policies : "vehicle_id"
    Policies      ||--o{ Claims : "policy_id"
    Claims        ||--o{ Claim_payments : "claim_id"
```

| Foreign key | References |
|---|---|
| `Policies.policyholder_id` | `Policyholders.policyholder_id` |
| `Policies.vehicle_id` | `Vehicles.vehicle_id` |
| `Claims.policy_id` | `Policies.policy_id` |
| `Claim_payments.claim_id` | `Claims.claim_id` |

## Setup

**Platform:** Microsoft SQL Server, run in SQL Server Management Studio (SSMS).

1. Run `sql/00_setup.sql`. It creates the `AutoInsuranceAnalysis` database, the five tables, the primary and foreign keys, and join-column indexes. It does **not** load any data.
2. Import the CSV files into the existing tables in this order, so parent tables load before child tables:
   1. `policyholders.csv`
   2. `vehicles.csv`
   3. `policies.csv`
   4. `claims.csv`
   5. `claim_payments.csv`
3. In SSMS, use **Tasks > Import Data** (the SQL Server Import and Export Wizard) to load into the existing tables. The "Import Flat File" wizard creates a new table and will fail if one already exists. Confirm the date columns import as dates.
4. Run the row-count query at the end of `00_setup.sql` to confirm the import.
5. Make sure SSMS is set to the `AutoInsuranceAnalysis` database, then run scripts `01` through `06` in order.

## Repository Structure

```
Auto-Insurance-SQL-Analysis/
├── README.md
├── data/
|   ├── claim_payments.csv
│   ├── claims.csv
│   ├── vehicles.csv
│   ├── policies.csv
│   └── policyholders.csv                  
├── sql/
│   ├── 00_setup.sql
│   ├── 01_exploration.sql
│   ├── 02_portfolio_analysis.sql
│   ├── 03_claims_analysis.sql
│   ├── 04_join_analysis.sql
│   ├── 05_advanced_analysis.sql
│   └── 06_payment_and_validation.sql
└── findings/
    └── analysis_summary.md
```

## Technical Skills Demonstrated

| Script | Concepts |
|---|---|
| `00_setup` | Table design, data types, primary keys, foreign keys, indexes |
| `01_exploration` | `SELECT`, `DISTINCT`, `COUNT`, `MIN`/`MAX`, `GROUP BY`, `ORDER BY` |
| `02_portfolio_analysis` | Aggregation (`AVG`, `SUM`, `COUNT`), `INNER JOIN` |
| `03_claims_analysis` | Aggregation by peril, state, status and coverage; subquery for percentages |
| `04_join_analysis` | Multi-table joins, `HAVING`, CTEs |
| `05_advanced_analysis` | CTEs, window functions (`RANK() OVER`), `CASE WHEN`, date calculations (`DATEDIFF`, `DATEADD`) |
| `06_payment_and_validation` | `LEFT JOIN` with `COALESCE`, reconciliation checks, `DATEDIFF`, CTEs |

