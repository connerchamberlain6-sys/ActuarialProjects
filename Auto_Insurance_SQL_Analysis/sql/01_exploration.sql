-- AUTO INSURANCE PORTFOLIO & CLAIMS ANALYSIS
-- SECTION 1: DATABASE EXPLORATION

--1. Count the total number of policyholders, vehicles, policies, claims, and payments:
SELECT
    COUNT(*) AS number_of_policyholders
FROM
    Policyholders;

SELECT
    COUNT(*) AS number_of_vehicles
FROM
    Vehicles;

SELECT
    COUNT(*) AS number_of_policies
FROM
    Policies;

SELECT
    COUNT(*) AS number_of_claims
FROM
    Claims;

SELECT
    COUNT(*) AS number_of_payments
FROM
    Claim_payments;

--2. Identify the different insurance coverages:
SELECT DISTINCT
    coverage AS coverage_types
FROM
    Policies;

--3. Count policies by coverage type:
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

--4. Calculate the average annual premium:
SELECT
    ROUND(AVG(annual_premium), 2) AS average_annual_premium
FROM
    Policies;

--5. Identify the minimum and maximum claim amounts:
SELECT
    ROUND(MIN(claim_amount), 2) AS minimum_claim,
    ROUND(MAX(claim_amount), 2) AS maximum_claim
FROM
    Claims;

--6. Count claims by status:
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

--7. Identify the different types of perils represented in the claims data:
SELECT DISTINCT
    peril AS peril_types
FROM
    Claims;