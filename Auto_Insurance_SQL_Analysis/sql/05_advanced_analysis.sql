-- AUTO INSURANCE PORTFOLIO & CLAIMS ANALYSIS
-- SECTION 5: Risk Segmentation and Advanced SQL

--1. Rank states by total claim amount:
SELECT
    RANK() OVER (
        ORDER BY SUM(claim_amount) DESC
    ) AS state_rank,
    loss_state,
    ROUND(SUM(claim_amount), 2) AS total_claim_amount
FROM
    Claims
GROUP BY
    loss_state
ORDER BY
    state_rank;

--2. Rank vehicle makes by average claim severity:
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

--3. Compare claim severity across policyholder credit bands:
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

--4. Investigate differences in claim amounts across age groups:
-- Note: age is calculated as of today (GETDATE()), not as of the loss date.
WITH PolicyholderAges AS (
    SELECT
        ph.policyholder_id,
        DATEDIFF(YEAR, ph.date_of_birth, GETDATE())
        -
        CASE
            WHEN DATEADD(YEAR, DATEDIFF(YEAR, ph.date_of_birth, GETDATE()), ph.date_of_birth) > GETDATE()
            THEN 1
            ELSE 0
        END AS age
    FROM
        Policyholders AS ph
),
AgeGroups AS (
    SELECT
        pa.policyholder_id,
        CASE
            WHEN pa.age < 20 THEN 'Under 20'
            WHEN pa.age BETWEEN 20 AND 29 THEN '20s'
            WHEN pa.age BETWEEN 30 AND 39 THEN '30s'
            WHEN pa.age BETWEEN 40 AND 49 THEN '40s'
            WHEN pa.age BETWEEN 50 AND 59 THEN '50s'
            ELSE '60+'
        END AS age_group,
        CASE
            WHEN pa.age < 20 THEN 1
            WHEN pa.age BETWEEN 20 AND 29 THEN 2
            WHEN pa.age BETWEEN 30 AND 39 THEN 3
            WHEN pa.age BETWEEN 40 AND 49 THEN 4
            WHEN pa.age BETWEEN 50 AND 59 THEN 5
            ELSE 6
        END AS age_group_order
    FROM
        PolicyholderAges AS pa
)
SELECT
    ag.age_group,
    ROUND(SUM(c.claim_amount), 2) AS total_claim_amount,
    ROUND(AVG(c.claim_amount), 2) AS average_claim_amount
FROM
    AgeGroups AS ag
    INNER JOIN Policies AS p ON ag.policyholder_id = p.policyholder_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    ag.age_group,
    ag.age_group_order
ORDER BY
    ag.age_group_order;

--5. Compare claims involving newer and older vehicles:
-- Assumption: "New" means a vehicle 5 years old or newer, measured against
-- the current year (GETDATE()). The cutoff is arbitrary and results will
-- shift as the calendar year changes.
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

--6. Identify policyholders with the highest number of claims:
SELECT
    RANK() OVER (
        ORDER BY COUNT(*) DESC
    ) AS claim_count_rank,
    ph.policyholder_id,
    COUNT(*) AS claim_count
FROM
    Policyholders AS ph
    INNER JOIN Policies AS p ON ph.policyholder_id = p.policyholder_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    ph.policyholder_id
ORDER BY
    claim_count_rank;

--7. Identify the highest-payment claims using the payment table:
WITH ClaimPaymentTotals AS (
    SELECT
        claim_id,
        SUM(amount) AS total_payment
    FROM
        Claim_payments
    GROUP BY
        claim_id
)
SELECT
    RANK() OVER (
        ORDER BY total_payment DESC
    ) AS claim_payment_rank,
    claim_id,
    ROUND(total_payment, 2) AS total_payment
FROM
    ClaimPaymentTotals
ORDER BY
    claim_payment_rank;