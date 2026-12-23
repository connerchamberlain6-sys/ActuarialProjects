-- AUTO INSURANCE PORTFOLIO & CLAIMS ANALYSIS
-- SECTION 2: PREMIUM & PORTFOLIO ANALYSIS

--1. Calculate the average annual premium by coverage type:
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

--2. Calculate the total annual premium by state:
SELECT
    ph.state AS state,
    ROUND(SUM(p.annual_premium), 2) AS total_premium_per_state,
    COUNT(*) AS policy_count
FROM
    Policies AS p
    INNER JOIN Policyholders AS ph ON p.policyholder_id = ph.policyholder_id
GROUP BY
    ph.state
ORDER BY
    state ASC;

--3. Identify the most common deductible amounts:
SELECT
    deductible,
    COUNT(*) AS policy_count
FROM
    Policies
GROUP BY
    deductible
ORDER BY
    policy_count DESC;

--4. Compare average premiums across policy statuses:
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

--5. Calculate average premiums by vehicle make:
SELECT
    v.make AS vehicle_make,
    COUNT(*) AS policy_count,
    ROUND(AVG(p.annual_premium), 2) AS average_annual_premium
FROM
    Vehicles AS v
    INNER JOIN Policies AS p ON v.vehicle_id = p.vehicle_id
GROUP BY
    v.make
ORDER BY
    average_annual_premium DESC;

--6. Identify states with the highest average premiums:
SELECT
    ph.state AS state,
    COUNT(*) AS policy_count,
    ROUND(AVG(p.annual_premium), 2) AS average_premium_per_state
FROM
    Policies AS p
    INNER JOIN Policyholders AS ph ON p.policyholder_id = ph.policyholder_id
GROUP BY
    ph.state
ORDER BY
    average_premium_per_state DESC;

--7. Identify vehicle makes with the highest average market values:
SELECT
    make AS vehicle_make,
    COUNT(*) AS vehicle_count,
    ROUND(AVG(market_value), 2) AS average_market_value
FROM
    Vehicles
GROUP BY
    make
ORDER BY
    average_market_value DESC;