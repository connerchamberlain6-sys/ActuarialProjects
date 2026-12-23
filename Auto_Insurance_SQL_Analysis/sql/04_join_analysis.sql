-- AUTO INSURANCE PORTFOLIO & CLAIMS ANALYSIS
-- SECTION 4: Relational Database Analysis

--1. Calculate average claim amount by policyholder state:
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

--2. Calculate average claim amount by vehicle make:
SELECT
    v.make,
    COUNT(*) AS claim_count,
    ROUND(AVG(c.claim_amount), 2) AS average_claim_amount
FROM
    Vehicles AS v
    INNER JOIN Policies AS p ON v.vehicle_id = p.vehicle_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    v.make
ORDER BY
    average_claim_amount DESC;

--3. Compare claim amounts across vehicle model years:
SELECT
    v.model_year,
    COUNT(*) AS claim_count,
    ROUND(AVG(c.claim_amount), 2) AS average_claim_amount,
    ROUND(SUM(c.claim_amount), 2) AS total_claim_amount
FROM
    Vehicles AS v
    INNER JOIN Policies AS p ON v.vehicle_id = p.vehicle_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    v.model_year
ORDER BY
    v.model_year;

--4. Identify policyholders with multiple claims:
SELECT
    ph.policyholder_id,
    COUNT(*) AS claim_count
FROM
    Policies AS p
    INNER JOIN Policyholders AS ph ON p.policyholder_id = ph.policyholder_id
    INNER JOIN Claims AS c ON p.policy_id = c.policy_id
GROUP BY
    ph.policyholder_id
HAVING
    COUNT(*) > 1
ORDER BY
    claim_count DESC;

--5. Identify vehicle makes associated with the greatest number of claims:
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

--6. Calculate total claim payments by state:
SELECT
    c.loss_state,
    ROUND(SUM(cp.amount), 2) AS total_claim_payment
FROM
    Claims AS c
    INNER JOIN Claim_payments AS cp ON c.claim_id = cp.claim_id
GROUP BY
    c.loss_state
ORDER BY
    total_claim_payment DESC;

--7. Compare annual premiums with claim amounts by coverage type:
-- Note: this is NOT a formal loss ratio. Total premium covers all policies,
-- while total claims cover only policies with claims, and the premium and
-- claim periods may not be compatible.
WITH Premium_Totals AS (
    SELECT
        coverage,
        SUM(annual_premium) AS total_premium,
        AVG(annual_premium) AS average_premium
    FROM
        Policies
    GROUP BY
        coverage
),
Claim_Totals AS (
    SELECT
        p.coverage,
        SUM(c.claim_amount) AS total_claims,
        AVG(c.claim_amount) AS average_claim
    FROM
        Policies AS p
        INNER JOIN Claims AS c ON p.policy_id = c.policy_id
    GROUP BY
        p.coverage
)
SELECT
    pt.coverage,
    ROUND(pt.total_premium, 2) AS total_annual_premium,
    ROUND(ct.total_claims, 2) AS total_claim_amount,
    ROUND(pt.average_premium, 2) AS average_annual_premium,
    ROUND(ct.average_claim, 2) AS average_claim_amount
FROM
    Premium_Totals AS pt
    INNER JOIN Claim_Totals AS ct ON pt.coverage = ct.coverage;