/*
    AUTO INSURANCE PORTFOLIO & CLAIMS ANALYSIS
    FILE: 00_setup.sql
    PLATFORM: Microsoft SQL Server (SSMS)

    PURPOSE
    -------
    Creates the project database, five relational tables, primary keys,
    foreign keys, and supporting indexes.

    IMPORTANT
    ---------
    1. This script creates the database structure; it does NOT import the CSV files.
    2. Run this script first in SSMS.
    3. Import the five CSV files into the tables created below, using the same
       column names and order shown in each CREATE TABLE statement.
    4. Keep the ID columns as supplied in the CSV files. They are not IDENTITY
       columns because the CSV files already contain the key values.
    5. The date columns are defined as DATE. In the Import Flat File / Import Data
       wizard, ensure date values are recognized as dates. If you import them as
       text, convert them before running the analysis scripts.

    CSV IMPORT ORDER
    ----------------
    1. policyholders.csv
    2. vehicles.csv
    3. policies.csv
    4. claims.csv
    5. claim_payments.csv

    RELATIONSHIPS
    -------------
    Policyholders (1) ---- (many) Policies
    Vehicles      (1) ---- (many) Policies
    Policies      (1) ---- (many) Claims
    Claims        (1) ---- (many) Claim_payments

    NOTE: This script does not DROP existing databases or tables. It is safe to
    re-run for an existing project database, provided existing table structures
    are compatible with these definitions.
*/

/*==============================================================
  1. CREATE AND SELECT DATABASE
==============================================================*/
IF DB_ID(N'AutoInsuranceAnalysis') IS NULL
BEGIN
    CREATE DATABASE AutoInsuranceAnalysis;
END;
GO

USE AutoInsuranceAnalysis;
GO

/*==============================================================
  2. CREATE TABLES
==============================================================*/

-- Policyholders: one record per insured/customer.
IF OBJECT_ID(N'dbo.Policyholders', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Policyholders
    (
        policyholder_id INT           NOT NULL,
        full_name       NVARCHAR(100) NULL,
        date_of_birth   DATE          NULL,
        state           CHAR(2)       NULL,
        city            NVARCHAR(100) NULL,
        zip_code        VARCHAR(10)   NULL,
        licensed_since  DATE          NULL,
        credit_band     VARCHAR(20)   NULL,

        CONSTRAINT PK_Policyholders
            PRIMARY KEY (policyholder_id)
    );
END;
GO

-- Vehicles: one record per insured vehicle.
IF OBJECT_ID(N'dbo.Vehicles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Vehicles
    (
        vehicle_id  INT           NOT NULL,
        vin         VARCHAR(25)   NULL,
        make        NVARCHAR(50)  NULL,
        model       NVARCHAR(50)  NULL,
        model_year  SMALLINT      NULL,
        body_type   NVARCHAR(30)  NULL,
        market_value DECIMAL(12,2) NULL,

        CONSTRAINT PK_Vehicles
            PRIMARY KEY (vehicle_id)
    );
END;
GO

-- Policies: connects a policyholder and vehicle to an insurance policy.
IF OBJECT_ID(N'dbo.Policies', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Policies
    (
        policy_id       INT            NOT NULL,
        policy_number   VARCHAR(30)    NULL,
        policyholder_id INT            NOT NULL,
        vehicle_id      INT            NOT NULL,
        coverage        VARCHAR(40)    NULL,
        deductible      INT            NULL,
        annual_premium  DECIMAL(12,2)  NULL,
        start_date      DATE           NULL,
        end_date        DATE           NULL,
        status          VARCHAR(20)    NULL,

        CONSTRAINT PK_Policies
            PRIMARY KEY (policy_id)
    );
END;
GO

-- Claims: one record per reported claim.
IF OBJECT_ID(N'dbo.Claims', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Claims
    (
        claim_id       INT            NOT NULL,
        claim_number   VARCHAR(30)    NULL,
        policy_id      INT            NOT NULL,
        loss_date      DATE           NULL,
        reported_on    DATE           NULL,
        loss_state     CHAR(2)        NULL,
        peril          VARCHAR(40)    NULL,
        status         VARCHAR(20)    NULL,
        claim_amount   DECIMAL(12,2)  NULL,
        reserve_amount DECIMAL(12,2)  NULL,
        paid_total     DECIMAL(12,2)  NULL,

        CONSTRAINT PK_Claims
            PRIMARY KEY (claim_id)
    );
END;
GO

-- Claim_payments: one record per payment made toward a claim.
IF OBJECT_ID(N'dbo.Claim_payments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Claim_payments
    (
        payment_id INT            NOT NULL,
        claim_id   INT            NOT NULL,
        paid_on    DATE           NULL,
        amount     DECIMAL(12,2)  NULL,
        payee      NVARCHAR(100)  NULL,
        method     VARCHAR(30)   NULL,

        CONSTRAINT PK_Claim_payments
            PRIMARY KEY (payment_id)
    );
END;
GO

/*==============================================================
  3. ADD FOREIGN KEY RELATIONSHIPS
==============================================================*/

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_Policies_Policyholders'
      AND parent_object_id = OBJECT_ID(N'dbo.Policies')
)
BEGIN
    ALTER TABLE dbo.Policies
    ADD CONSTRAINT FK_Policies_Policyholders
        FOREIGN KEY (policyholder_id)
        REFERENCES dbo.Policyholders (policyholder_id);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_Policies_Vehicles'
      AND parent_object_id = OBJECT_ID(N'dbo.Policies')
)
BEGIN
    ALTER TABLE dbo.Policies
    ADD CONSTRAINT FK_Policies_Vehicles
        FOREIGN KEY (vehicle_id)
        REFERENCES dbo.Vehicles (vehicle_id);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_Claims_Policies'
      AND parent_object_id = OBJECT_ID(N'dbo.Claims')
)
BEGIN
    ALTER TABLE dbo.Claims
    ADD CONSTRAINT FK_Claims_Policies
        FOREIGN KEY (policy_id)
        REFERENCES dbo.Policies (policy_id);
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = N'FK_Claim_payments_Claims'
      AND parent_object_id = OBJECT_ID(N'dbo.Claim_payments')
)
BEGIN
    ALTER TABLE dbo.Claim_payments
    ADD CONSTRAINT FK_Claim_payments_Claims
        FOREIGN KEY (claim_id)
        REFERENCES dbo.Claims (claim_id);
END;
GO

/*==============================================================
  4. CREATE INDEXES FOR FOREIGN KEY / JOIN COLUMNS
==============================================================*/

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Policies_policyholder_id'
      AND object_id = OBJECT_ID(N'dbo.Policies')
)
    CREATE INDEX IX_Policies_policyholder_id
        ON dbo.Policies (policyholder_id);
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Policies_vehicle_id'
      AND object_id = OBJECT_ID(N'dbo.Policies')
)
    CREATE INDEX IX_Policies_vehicle_id
        ON dbo.Policies (vehicle_id);
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Claims_policy_id'
      AND object_id = OBJECT_ID(N'dbo.Claims')
)
    CREATE INDEX IX_Claims_policy_id
        ON dbo.Claims (policy_id);
GO

IF NOT EXISTS
(
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Claim_payments_claim_id'
      AND object_id = OBJECT_ID(N'dbo.Claim_payments')
)
    CREATE INDEX IX_Claim_payments_claim_id
        ON dbo.Claim_payments (claim_id);
GO

/*==============================================================
  5. VERIFY DATABASE OBJECTS AND RELATIONSHIPS
==============================================================*/

SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

SELECT
    fk.name AS foreign_key_name,
    OBJECT_NAME(fk.parent_object_id) AS referencing_table,
    COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS referencing_column,
    OBJECT_NAME(fk.referenced_object_id) AS referenced_table,
    COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS referenced_column
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
    ON fk.object_id = fkc.constraint_object_id
ORDER BY referencing_table, foreign_key_name;
GO

-- After importing the CSV files, run row counts to confirm the import.
SELECT 'Policyholders' AS table_name, COUNT(*) AS row_count FROM dbo.Policyholders
UNION ALL
SELECT 'Vehicles', COUNT(*) FROM dbo.Vehicles
UNION ALL
SELECT 'Policies', COUNT(*) FROM dbo.Policies
UNION ALL
SELECT 'Claims', COUNT(*) FROM dbo.Claims
UNION ALL
SELECT 'Claim_payments', COUNT(*) FROM dbo.Claim_payments;
GO
