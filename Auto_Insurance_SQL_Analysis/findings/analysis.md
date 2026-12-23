# Auto Insurance & Claims Analysis

## Overview
This project analyzes a relational auto insurance database using SQL Server SSMS. It covers premium and portfolio analysis, claim severity, risk segmentation, claim payments and data validation.

- **Data source:** https://www.kaggle.com/datasets/generaterealdata/synthetic-auto-insurance-claims/data
- **Tables used:** policies.csv, policyholders.csv, vehicles.csv, claims.csv, claim_payments.csv

## Phases
1. Database Exploration
2. Premium and Portfolio Analysis
3. Claims Analysis
4. Relational Database Analysis
5. Advanced SQL
6. Payment and Data Validation

## Findings

### 1. Database Exploration Key Questions/Findings
1. What does the distribution of claims statuses look like?

Paid claims make up over 75% of all claims (77.69%), followed by denied claims (10.81%), claims under investigation (4.32%), claims under review (4.08%), and filed claims (3.10%).

SQL QUERY:
```sql
SELECT
    status,
    COUNT(*) AS number_of_claims,
    ROUND(
        CAST(COUNT(*) AS FLOAT) / SUM(COUNT(*)) OVER() * 100,
        2
    ) AS percentage_of_total_claims
FROM
    Claims
GROUP BY
    status
ORDER BY
    number_of_claims DESC;
```

RESULTS:
| status        | number_of_claims | percentage_of_total_claims |
| :------------ | ---------------: | -------------------------: |
| paid          | 38843            | 77.69                      |
| denied        | 5406             | 10.81                      |
| investigation | 2159             | 4.32                       |
| under_review  | 2041             | 4.08                       |
| filed         | 1551             | 3.1                        |


2. What is the breakdown of policy types?

Comprehensive coverage makes up almost half of the policies (45.66%), followed by collision (30.29%), and lastly liability (24.04%).

SQL QUERY:
```sql
SELECT
    coverage,
    COUNT(*) AS policy_count,
    ROUND(
        CAST(COUNT(*) AS FLOAT) / SUM(COUNT(*)) OVER() * 100,
        2
    ) AS percentage_of_policy_types
FROM
    Policies
GROUP BY
    coverage
ORDER BY
    policy_count DESC;
```

RESULTS:
| coverage      | policy_count | percentage_of_policy_types |
| :------------ | -----------: | -------------------------: |
| comprehensive | 16895        | 45.66                      |
| collision     | 11209        | 30.29                      |
| liability     | 8896         | 24.04                      |

### 2. Premium and Portfolio Analysis Key Questions/Findings
1. How do the average annual premiums compare for the different coverage types?

As expected, the average annual premium for comprehensive coverage was the highest at $2692.77, followed by collision coverage at $1851.60, and lastly liability coverage at $995.34.

SQL QUERY:
```sql
SELECT
    coverage,
    COUNT(*) AS policy_count,
    ROUND(AVG(annual_premium), 2) AS average_premium_per_coverage
FROM
    Policies
GROUP BY
    coverage
ORDER BY
    average_premium_per_coverage DESC;
```

RESULTS:
| coverage      | policy_count | average_premium_per_coverage |
| :------------ | -----------: | ---------------------------: |
| comprehensive | 16895        | 2692.77                      |
| collision     | 11209        | 1851.6                       |
| liability     | 8896         | 995.34                       |

2. How do the totals and averages of annual premiums compare across the given states?

The average annual premium across the states ranged from $2,003.17 in Illinois to $2,062.67 in Georgia. Total annual premiums generally tracked the number of policies in each state. Texas had the highest total annual premium at $12,326,148.79 and the most policies (6,097), while Kansas had the lowest total at $2,866,896.88 and the fewest policies (1,423). One exception to the overall pattern was Washington, which had a slightly higher total premium than Colorado ($4,355,306.40 compared with $4,344,590.33) despite having fewer policies (2,126 compared with 2,152). The full results are shown in the table below.

SQL QUERY:
```sql
SELECT
    ph.state AS state,
    ROUND(SUM(p.annual_premium), 2) AS total_premium_per_state,
    ROUND(AVG(p.annual_premium), 2) AS average_premium_per_state,
    COUNT(*) AS policy_count
FROM
    Policies AS p
    INNER JOIN Policyholders AS ph ON p.policyholder_id = ph.policyholder_id
GROUP BY
    ph.state
ORDER BY
    total_premium_per_state DESC;
```

RESULTS:
| state | total_premium_per_state | average_premium_per_state | policy_count |
| :---- | ----------------------: | ------------------------: | -----------: |
| TX    | 12326148.79             | 2021.67                   | 6097         |
| CA    | 11901101.61             | 2011                      | 5918         |
| FL    | 9897671.21              | 2056.87                   | 4812         |
| NY    | 6037685.72              | 2030.84                   | 2973         |
| IL    | 4406980.23              | 2003.17                   | 2200         |
| GA    | 4393488.91              | 2062.67                   | 2130         |
| WA    | 4355306.40              | 2048.59                   | 2126         |
| CO    | 4344590.33              | 2018.86                   | 2152         |
| AZ    | 3996816.2               | 2049.65                   | 1950         |
| LA    | 3778988.36              | 2027.35                   | 1864         |
| OK    | 3673344.59              | 2033.97                   | 1806         |
| OH    | 3124397.14              | 2017.04                   | 1549         |
| KS    | 2866896.88              | 2014.69                   | 1423         |

3. What do the average annual premiums across different policy statuses look like?

The average annual premium is highest on active policies with an average of $2062.45, followed by cancelled policies at $2040.93, and lastly expired policies at $2019.75. The highest count by far is expired policies with 27401. The next highest is active policies at 7867, then last is cancelled policies at 1732.

SQL QUERY:
```sql
SELECT
    status,
    COUNT(*) AS policy_count,
    ROUND(AVG(annual_premium), 2) AS average_annual_premium
FROM
    Policies
GROUP BY
    status
ORDER BY
    average_annual_premium DESC;
```

RESULTS:
| status    | policy_count | average_annual_premium |
| :-------- | -----------: | ---------------------: |
| active    | 7867         | 2062.45                |
| cancelled | 1732         | 2040.93                |
| expired   | 27401        | 2019.75                |

### 3. Claims Analysis Key Questions/Findings

1. What can you tell from the average claim amount for each policy type?

The average claim amount by coverage type follows the same ranking as the average premium. Comprehensive policies have the highest average claim amount, followed by collision policies and then liability policies. This shows a similar pattern in the rankings of average premiums and average claim amounts across the three coverage types. However, because this comparison is based on only three aggregated categories, it does not by itself establish a statistical correlation.

SQL QUERY:
```sql
SELECT
    p.coverage AS coverage_type,
    COUNT(*) AS claim_count,
    ROUND(AVG(c.claim_amount), 2) AS average_claim_amount
FROM
    Policies AS p
    INNER JOIN Claims AS c ON c.policy_id = p.policy_id
GROUP BY
    p.coverage
ORDER BY
    average_claim_amount DESC;
```

RESULTS:
| coverage_type | claim_count | average_claim_amount |
| :------------ | ----------: | -------------------: |
| comprehensive | 22736       | 7487.22              |
| collision     | 15169       | 7403.89              |
| liability     | 12095       | 7160.48              |

2. What do the claim amounts look like across claim statuses?

Paid claims account for the largest total claim amount, followed by denied, investigation, under_review, and filed claims. This follows the same order as the total claim counts, which suggests that the overall claim amounts are largely influenced by the volume of claims within each status. However, the average claim amounts follow a different pattern. Filed claims have the highest average claim amount, while claims under review have the lowest. Interestingly, denied claims have the second-highest average claim amount despite having the second-highest total claim count.

SQL QUERY:
```sql
SELECT
    status,
    COUNT(*) AS claim_count,
    ROUND(SUM(claim_amount), 2) AS total_claim_amount,
    ROUND(AVG(claim_amount), 2) AS average_claim_amount
FROM
    Claims
GROUP BY
    status
ORDER BY
    total_claim_amount DESC;
```

RESULTS:
| status        | claim_count | total_claim_amount | average_claim_amount |
| :------------ | ----------: | -----------------: | -------------------: |
| paid          | 38843       | 286909584.69       | 7386.39              |
| denied        | 5406        | 40271987.22        | 7449.5               |
| investigation | 2159        | 15848360.65        | 7340.6               |
| under_review  | 2041        | 14328830.64        | 7020.5               |
| filed         | 1551        | 11786221.27        | 7599.11              |

3. How do claims compare for newer vehicles (5 years old or less) versus older vehicles (more than 5 years old)?

The newer-vehicle group has about 7,700 fewer claims than the older-vehicle group, which contributes to its lower total claim amount. However, the average claim amount is slightly higher for the newer-vehicle group than for the older-vehicle group. Vehicle age is estimated using the current calendar year minus the model year, so the groups represent an approximate calendar-year age rather than the vehicle's exact age.

SQL QUERY:
```sql
WITH VehicleAge AS (
    SELECT
        vehicle_id,
        YEAR(GETDATE()) - model_year AS vehicle_age
    FROM
        Vehicles
),
AgeGroup AS (
    SELECT
        vehicle_id,
        CASE
            WHEN vehicle_age <= 5 THEN 'New'
            ELSE 'Old'
        END AS age_group
    FROM
        VehicleAge
)
SELECT
    ag.age_group,
    COUNT(*) AS claim_count,
    ROUND(SUM(c.claim_amount), 2) AS total_claim_amount,
    ROUND(AVG(c.claim_amount), 2) AS average_claim_amount
FROM
    AgeGroup AS ag
    INNER JOIN Policies AS p ON ag.vehicle_id = p.vehicle_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    ag.age_group
ORDER BY
    ag.age_group;
```

RESULTS:
| age_group | claim_count | total_claim_amount | average_claim_amount |
| :-------- | ----------: | -----------------: | -------------------: |
| New       | 21138       | 156905355.72       | 7422.9               |
| Old       | 28862       | 212239628.76       | 7353.6               |

### 4. Relational Database Analysis Key Questions/Findings

1. How do claim counts and average claim amounts vary by policyholder state?

Across the 13 states in the dataset, the average claim amount varies by just under $800. Louisiana has the highest average claim amount at $7,812.38, while Ohio has the lowest at $7,040.92. Ranked from highest to lowest average claim amount, the states are Louisiana, Illinois, Texas, Oklahoma, Florida, Colorado, Georgia, Kansas, Arizona, California, Washington, New York, and Ohio. Claim counts also vary substantially by state, with Texas having the highest count (8,183) and Kansas the lowest (1,955). 

SQL QUERY:
```sql
SELECT
    ph.state,
    COUNT(*) AS claim_count,
    ROUND(AVG(c.claim_amount), 2) AS average_claim_amount
FROM
    Policyholders AS ph
    INNER JOIN Policies AS p ON ph.policyholder_id = p.policyholder_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    ph.state
ORDER BY
    average_claim_amount DESC;
```
RESULTS:
| state | claim_count | average_claim_amount |
| :---- | ----------: | -------------------: |
| LA    | 2463        | 7812.38              |
| IL    | 2912        | 7570.8               |
| TX    | 8183        | 7551.06              |
| OK    | 2394        | 7474.54              |
| FL    | 6513        | 7471.97              |
| CO    | 2976        | 7441.64              |
| GA    | 2906        | 7427.82              |
| KS    | 1955        | 7321.9               |
| AZ    | 2626        | 7264.64              |
| CA    | 7957        | 7249.9               |
| WA    | 2970        | 7125.28              |
| NY    | 4076        | 7106.86              |
| OH    | 2069        | 7040.92              |

2. How do claim counts vary by vehicle make?

Ford has the highest claim count by vehicle make (6,590), while Kia has the lowest (1,616). The largest drops in the ranking occur between Toyota (6,519) and Honda (4,994), Honda (4,994) and Chevrolet (3,480), and Subaru (3,193) and Mini (1,774). The full counts are shown in the table below. These are raw claim counts, so they do not establish that one make is riskier than another; the counts may also reflect how many vehicles or policies of each make are represented in the dataset. Claim frequency relative to the number of insured vehicles or policies would provide a more meaningful comparison of risk.

SQL QUERY:
```sql
SELECT
    v.make,
    COUNT(*) AS claim_count
FROM
    Vehicles AS v
    INNER JOIN Policies AS p ON v.vehicle_id = p.vehicle_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    v.make
ORDER BY
    claim_count DESC;
```

RESULTS:
| make       | claim_count |
| :--------- | ----------: |
| Ford       | 6590        |
| Toyota     | 6519        |
| Honda      | 4994        |
| Chevrolet  | 3480        |
| Tesla      | 3389        |
| Nissan     | 3344        |
| Jeep       | 3340        |
| Hyundai    | 3302        |
| Subaru     | 3193        |
| Mini       | 1774        |
| Mazda      | 1758        |
| Ram        | 1742        |
| BMW        | 1708        |
| Volkswagen | 1630        |
| Chrysler   | 1621        |
| Kia        | 1616        |


### 5. Risk Segmentation and Advanced SQL Key Questions/Findings

1. What does the claim severity look like based on vehicle make?

Toyota had the highest average claim severity at $7,796.05, while Subaru had the lowest at $7,043.50, a range of $752.55. The full results for each make are shown in the table below.

SQL QUERY:
```sql
SELECT
    RANK() OVER (
        ORDER BY AVG(c.claim_amount) DESC
    ) AS claim_severity_rank,
    v.make,
    ROUND(AVG(c.claim_amount), 2) AS claim_severity
FROM
    Vehicles AS v
    INNER JOIN Policies AS p ON v.vehicle_id = p.vehicle_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    v.make
ORDER BY
    claim_severity_rank;
```

RESULTS:
| claim_severity_rank | make       | claim_severity |
| ------------------: | :--------- | -------------: |
| 1                   | Toyota     | 7796.05        |
| 2                   | Chevrolet  | 7525.11        |
| 3                   | Mazda      | 7497.53        |
| 4                   | Mini       | 7493.59        |
| 5                   | Jeep       | 7455.5         |
| 6                   | BMW        | 7399.12        |
| 7                   | Kia        | 7387.68        |
| 8                   | Ford       | 7386.16        |
| 9                   | Honda      | 7357.89        |
| 10                  | Nissan     | 7351.32        |
| 11                  | Chrysler   | 7290.6         |
| 12                  | Ram        | 7255.41        |
| 13                  | Hyundai    | 7131.04        |
| 14                  | Volkswagen | 7113.23        |
| 15                  | Tesla      | 7108.96        |
| 16                  | Subaru     | 7043.5         |

2. What does the claim severity look like for policyholders by credit band?

Average claim severity is highest for policyholders in the good credit band ($7,446.04), followed by fair ($7,412.88), poor ($7,315.09), and excellent ($7,251.86). The differences are relatively modest, and the ordering does not follow a simple, consistent progression across the credit bands. These results describe patterns in this dataset and do not establish that credit band causes differences in claim severity.

SQL QUERY:
```sql
SELECT
    ph.credit_band,
    ROUND(AVG(c.claim_amount), 2) AS claim_severity
FROM
    Policyholders AS ph
    INNER JOIN Policies AS p ON ph.policyholder_id = p.policyholder_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    ph.credit_band
ORDER BY
    claim_severity DESC;
```

RESULTS:
| credit_band | claim_severity |
| :---------- | -------------: |
| good        | 7446.04        |
| fair        | 7412.88        |
| poor        | 7315.09        |
| excellent   | 7251.86        |

### 6. Payment and Data Validation Analysis Key Questions/Findings

1. Which payment method was most prevalent?

The most common payment method was bank transfer, with 26,397 payments totaling $156,733,551.52. This was followed by checks, with 9,333 payments totaling $55,562,649.85, and card payments, with 3,113 payments totaling $17,402,532.21.

SQL QUERY:
```sql
SELECT
    method,
    ROUND(SUM(amount), 2) AS total_payment_amount,
    COUNT(*) AS payment_count
FROM
    Claim_payments
GROUP BY
    method
ORDER BY
    total_payment_amount DESC;
```

RESULTS:
| method        | total_payment_amount | payment_count |
| :------------ | -------------------: | ------------: |
| bank_transfer | 156733551.52         | 26397         |
| check         | 55562649.85          | 9333          |
| card          | 17402532.21          | 3113          |

2. How does the sum of individual claim payments compare to the "total paid" amount given?

The query returned no claims with a difference between the recorded paid total and the sum of their individual payment records. This indicates that the two payment totals are consistent for the claims included in the comparison.

SQL QUERY:
```sql
WITH PaymentTotals AS (
    SELECT
        claim_id,
        ROUND(SUM(amount), 2) AS individual_payment_total
    FROM
        Claim_payments
    GROUP BY
        claim_id
)
SELECT
    c.claim_id,
    ROUND(c.paid_total, 2) AS paid_total,
    COALESCE(pt.individual_payment_total, 0) AS individual_payment_total,
    ROUND(c.paid_total - COALESCE(pt.individual_payment_total, 0), 2) AS payment_difference
FROM
    Claims AS c
    LEFT JOIN PaymentTotals AS pt ON c.claim_id = pt.claim_id
WHERE
    ROUND(c.paid_total - COALESCE(pt.individual_payment_total, 0), 2) != 0;
```

RESULTS:
(No rows were returned because the query filters for claims with a nonzero payment difference. This indicates that no discrepancies were found by this comparison.)

3. What is the average time between the loss date and the day a claim was reported?

The average difference in days is 4.96 days.

SQL QUERY:
```sql
WITH DifferenceInDays AS (
    SELECT
        reported_on,
        loss_date,
        DATEDIFF(DAY, loss_date, reported_on) AS difference_in_days
    FROM
        Claims
)
SELECT
    CAST(ROUND(AVG(difference_in_days * 1.0), 2) AS DECIMAL(10, 2)) AS average_difference_in_days
FROM
    DifferenceInDays;
```

RESULTS:
This resulted in just one cell under the column average_difference_in_days and the value was 4.96.

## Overall Conclusion

This project used SQL to explore a relational auto insurance dataset across several areas, including policy premiums, claim severity, geographic differences, vehicle characteristics, payment activity, and data validation. The analysis demonstrated how aggregate measures such as claim counts, total claim amounts, and average claim amounts can reveal different aspects of an insurance portfolio.

One notable finding was that comprehensive coverage had both the highest average premium and the highest average claim amount among the three coverage types. The analysis also showed that claim volume and average claim amount do not always tell the same story: for example, paid claims accounted for the largest total claim amount, while filed claims had the highest average claim amount. In addition, the payment validation query returned no discrepancies between recorded paid totals and the sums of individual payment records.

Overall, this project provided practice using SQL Server to query related tables, aggregate and compare data, apply common table expressions and window functions, and communicate findings. The results describe this particular dataset and do not establish causation or necessarily reflect broader insurance industry trends. Further analysis using exposure measures, such as the number of insured vehicles or policies in each segment, could provide a more meaningful comparison of claim frequency across vehicle makes and other groups.

