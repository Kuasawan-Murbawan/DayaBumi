USE MerimenTrainDB;
GO

-- 1. Covering index for active-user profession filters (USR_DATA)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_USR_DATA_iPROFID_btACTIVE'
      AND object_id = OBJECT_ID(N'dbo.USR_DATA')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_USR_DATA_iPROFID_btACTIVE
    ON dbo.USR_DATA (iPROFID, btACTIVE)
    INCLUDE (vaNAME, vaEMAIL);
END
GO

-- 2. Composite index for per-user audit history timelines (USR_AUDITLOG)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_USR_AUDITLOG_iUSERID_dtLOGGED'
      AND object_id = OBJECT_ID(N'dbo.USR_AUDITLOG')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_USR_AUDITLOG_iUSERID_dtLOGGED
    ON dbo.USR_AUDITLOG (iUSERID, dtLOGGED DESC)
    INCLUDE (aACTION, vaREMARKS);
END
GO

-- 3. Optional: Reverse hobby-to-user lookup index on junction table (USR_HOBBYMAP)
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_USR_HOBBYMAP_iHOBBYID'
      AND object_id = OBJECT_ID(N'dbo.USR_HOBBYMAP')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_USR_HOBBYMAP_iHOBBYID
    ON dbo.USR_HOBBYMAP (iHOBBYID)
    INCLUDE (iUSERID, dtASSIGNED);
END