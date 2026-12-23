-- AUTO INSURANCE PORTFOLIO & CLAIMS ANALYSIS
-- SECTION 6: Payment and Data Validation Analysis

--1. Calculate total payments by payment method:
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

--2. Calculate average payment amount by payee:
SELECT
    payee,
    ROUND(AVG(amount), 2) AS average_payment_amount,
    COUNT(*) AS payment_count
FROM
    Claim_payments
GROUP BY
    payee
ORDER BY
    average_payment_amount DESC;

--3. Identify claims with multiple payments:
SELECT
    claim_id,
    COUNT(*) AS payment_count
FROM
    Claim_payments
GROUP BY
    claim_id
HAVING
    COUNT(*) > 1
ORDER BY
    payment_count DESC;

--4. Compare the sum of individual claim payments against the paid_total field in Claims:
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

--5. Identify claims where the payment total differs from recorded paid_total:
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
    ROUND(c.paid_total - COALESCE(pt.individual_payment_total, 0), 2) AS difference
FROM
    Claims AS c
    LEFT JOIN PaymentTotals AS pt ON c.claim_id = pt.claim_id
WHERE
    ROUND(c.paid_total, 2) <> ROUND(COALESCE(pt.individual_payment_total, 0), 2);

--6. Calculate the average time between loss_date and reported_on:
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

--7. Calculate the average time between claim reporting and first payment:
WITH FirstPayments AS (
    SELECT
        claim_id,
        MIN(paid_on) AS first_payment_date
    FROM
        Claim_payments
    GROUP BY
        claim_id
),
ReportingToPayment AS (
    SELECT
        c.claim_id,
        DATEDIFF(DAY, c.reported_on, fp.first_payment_date) AS days_to_first_payment
    FROM
        Claims AS c
        INNER JOIN FirstPayments AS fp ON c.claim_id = fp.claim_id
)
SELECT
    ROUND(AVG(days_to_first_payment * 1.0), 2) AS average_days_to_first_payment
FROM
    ReportingToPayment;
