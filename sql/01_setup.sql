-- Execute SQL Task #1 (before the Data Flow)
-- NOTE: do NOT use GO in an SSIS Execute SQL Task; GO is a client-tool
-- separator (SSMS), not T-SQL, and the task will fail with a syntax error.

-- 1. Audit log table
IF OBJECT_ID('dbo.audit_log', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.audit_log
    (
        Id              INT IDENTITY(1,1) PRIMARY KEY,
        PackageName     VARCHAR(200),
        TableName       VARCHAR(200),
        RecordsInserted INT DEFAULT 0,
        RecordsUpdated  INT DEFAULT 0,
        Dated           DATETIME2 DEFAULT GETDATE()
    );
END;

-- 2. Destination table
IF OBJECT_ID('dbo.Emails', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Emails
    (
        Id         INT PRIMARY KEY,
        First_name VARCHAR(50),
        Last_name  VARCHAR(50),
        Email      VARCHAR(100),
        Gender     CHAR(1)
    );
END;

-- 3. Recreate the staging table for updated records
IF OBJECT_ID('dbo.ZZ_Email_Updated', 'U') IS NOT NULL
    DROP TABLE dbo.ZZ_Email_Updated;

CREATE TABLE dbo.ZZ_Email_Updated
(
    Id         INT,
    First_name VARCHAR(50),
    Last_name  VARCHAR(50),
    Email      VARCHAR(100),
    Gender     CHAR(1)
);
