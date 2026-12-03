USE MerimenTrainDB;
GO

BEGIN TRY
    BEGIN TRAN;

    -- 1. Remove synthetic audit log rows first
    DELETE FROM dbo.USR_AUDITLOG
    WHERE vaREMARKS = N'Synthetic lab registration';

    -- 2. Remove any hobby mappings tied to synthetic lab users (FK safety)
    DELETE hm
    FROM dbo.USR_HOBBYMAP hm
    INNER JOIN dbo.USR_DATA u
        ON hm.iUSERID = u.iUSERID
    WHERE u.vaEMAIL LIKE N'%@merimen-lab.test';

    -- 3. Remove the 100,000 synthetic users
    DELETE FROM dbo.USR_DATA
    WHERE vaEMAIL LIKE N'%@merimen-lab.test';

    COMMIT TRAN;
    PRINT N'Synthetic Phase 4 lab rows cleaned up successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRAN;
    THROW;
END CATCH
GO

-- Verify clean baseline counts
SELECT COUNT(*) AS RemainingUsers     FROM dbo.USR_DATA     WITH (NOLOCK);
SELECT COUNT(*) AS RemainingAuditLogs FROM dbo.USR_AUDITLOG WITH (NOLOCK);
GO
