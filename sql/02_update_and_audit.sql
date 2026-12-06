-- Execute SQL Task #2 (after the Data Flow)
-- Parameter 0 (?) = User::RowCountInserted (set by the Row Count transformation)

DECLARE @Update INT;

UPDATE a
SET a.First_name = b.First_name,
    a.Last_name  = b.Last_name,
    a.Email      = b.Email,
    a.Gender     = b.Gender
FROM dbo.Emails AS a
INNER JOIN dbo.ZZ_Email_Updated AS b
    ON a.Id = b.Id;

SET @Update = @@ROWCOUNT;

INSERT INTO dbo.audit_log (PackageName, TableName, RecordsInserted, RecordsUpdated, Dated)
VALUES ('Package.dtsx', 'Emails', ?, @Update, GETDATE());
