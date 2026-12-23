-- AUTO INSURANCE PORTFOLIO & CLAIMS ANALYSIS
-- SECTION 3: Claims Analysis

--1. Calculate the total number of claims by peril:
SELECT
    peril,
    COUNT(*) AS claim_count
FROM
    Claims
GROUP BY
    peril
ORDER BY
    claim_count DESC;

--2. Calculate average claim severity by peril:
SELECT
    peril,
    COUNT(*) AS claim_count,
    ROUND(AVG(claim_amount), 2) AS average_claim_amount
FROM
    Claims
GROUP BY
    peril
ORDER BY
    average_claim_amount DESC;

--3. Calculate total claim amounts by state:
SELECT
    loss_state AS state,
    COUNT(*) AS claim_count,
    ROUND(SUM(claim_amount), 2) AS total_claim_amount
FROM
    Claims
GROUP BY
    loss_state
ORDER BY
    total_claim_amount DESC;

--4. Calculate average claim amounts by coverage type:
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

--5. Compare claim amounts across claim statuses:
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

--6. Calculate the percentage of claims in each status:
SELECT
    status,
    COUNT(*) AS claim_count,
    100.0 * COUNT(*) / (
        SELECT
            COUNT(*)
        FROM
            Claims
    ) AS percentage_of_claims
FROM
    Claims
GROUP BY
    status
ORDER BY
    claim_count DESC;

--7. Identify the perils responsible for the greatest total claim amounts:
SELECT
    peril,
    COUNT(*) AS claim_count,
    ROUND(SUM(claim_amount), 2) AS total_claim_amount
FROM
    Claims
GROUP BY
    peril
ORDER BY
    total_claim_amount DESC;

--8. Compare average reserve amounts across claim types:
SELECT
    peril,
    COUNT(*) AS claim_count,
    ROUND(AVG(reserve_amount), 2) AS average_reserve_amount
FROM
    Claims
GROUP BY
    peril
ORDER BY
    average_reserve_amount DESC;