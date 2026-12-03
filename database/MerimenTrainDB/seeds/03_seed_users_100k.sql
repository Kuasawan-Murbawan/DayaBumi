USE MerimenTrainDB;
GO

-- Verify baseline row counts before loading synthetic data
SELECT N'USR_PROF'     AS TableName, COUNT(*) AS TotalRows FROM dbo.USR_PROF     WITH (NOLOCK)
UNION ALL
SELECT N'USR_HOBBY',                 COUNT(*)              FROM dbo.USR_HOBBY    WITH (NOLOCK)
UNION ALL
SELECT N'USR_DATA',                  COUNT(*)              FROM dbo.USR_DATA     WITH (NOLOCK)
UNION ALL
SELECT N'USR_HOBBYMAP',              COUNT(*)              FROM dbo.USR_HOBBYMAP WITH (NOLOCK)
UNION ALL
SELECT N'USR_AUDITLOG',              COUNT(*)              FROM dbo.USR_AUDITLOG WITH (NOLOCK);
GO

-- Guard against duplicate runs
IF EXISTS (SELECT 1 FROM dbo.USR_DATA WITH (NOLOCK) WHERE vaEMAIL = N'trainee1@merimen-lab.test')
BEGIN
    PRINT N'Synthetic lab rows already exist. Run Step 4.9 cleanup first if you want a fresh load.';
    RETURN;
END

-- Dynamically map active profession IDs so FK_USR_DATA_iPROFID never fails
DECLARE @li_profcount INT;
SELECT @li_profcount = COUNT(*) FROM dbo.USR_PROF WITH (NOLOCK) WHERE btACTIVE = 1;

IF @li_profcount = 0
BEGIN
    RAISERROR(N'No active rows found in dbo.USR_PROF. Run 01_seed_lookups.sql first.', 16, 1);
    RETURN;
END

;WITH ProfPool AS (
    SELECT iPROFID, ROW_NUMBER() OVER (ORDER BY iPROFID) AS ProfRank
    FROM dbo.USR_PROF WITH (NOLOCK)
    WHERE btACTIVE = 1
),
E1(N) AS (SELECT 1 FROM (VALUES (1),(1),(1),(1),(1),(1),(1),(1),(1),(1)) dt(n)),
E2(N) AS (SELECT 1 FROM E1 a CROSS JOIN E1 b),                                 -- 100 rows
E4(N) AS (SELECT 1 FROM E2 a CROSS JOIN E2 b),                                 -- 10,000 rows
E5(N) AS (SELECT TOP 100000 ROW_NUMBER() OVER (ORDER BY (SELECT NULL))
          FROM E4 a CROSS JOIN E1 b)                                           -- 100,000 rows
INSERT INTO dbo.USR_DATA (
    vaNAME, vaEMAIL, vaPASSWDHASH, dtDOB, vaABOUTME, iPROFID,
    vaIC, siAGE, aGENDER, bCONTACTMASK, mnEXPECTEDSAL, nEXPYEARS, btACTIVE
)
SELECT
    N'Trainee User ' + CAST(e.N AS NVARCHAR(10)),
    N'trainee' + CAST(e.N AS NVARCHAR(10)) + N'@merimen-lab.test',
    N'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f',
    DATEADD(DAY, -(7300 + (e.N % 12000)), CAST(GETDATE() AS DATE)),
    N'Synthetic load-testing profile #' + CAST(e.N AS NVARCHAR(10)),
    p.iPROFID,
    RIGHT('900101' + RIGHT('000000' + CAST(e.N AS VARCHAR(6)), 6), 12),
    CAST(20 + (e.N % 35) AS SMALLINT),
    CASE WHEN e.N % 2 = 1 THEN 'M' ELSE 'F' END,
    (e.N % 16),                                                                -- Bitmask 0..15
    CAST(3500 + (e.N % 8000) AS MONEY),
    CAST((e.N % 15) + 0.5 AS NUMERIC(4,1)),
    CASE WHEN e.N % 10 = 0 THEN 0 ELSE 1 END                                   -- 90% active, 10% soft-deleted
FROM E5 e
INNER JOIN ProfPool p
    ON p.ProfRank = ((e.N - 1) % @li_profcount) + 1;
GO

-- Populate matching synthetic audit log entries for Experiment B2
INSERT INTO dbo.USR_AUDITLOG (iUSERID, aACTION, vaREMARKS, dtLOGGED)
SELECT
    iUSERID,
    'I',
    N'Synthetic lab registration',
    DATEADD(MINUTE, -(iUSERID % 50000), GETDATE())
FROM dbo.USR_DATA WITH (NOLOCK)
WHERE vaEMAIL LIKE N'%@merimen-lab.test';
GO

-- Refresh statistics and confirm counts
UPDATE STATISTICS dbo.USR_DATA;
UPDATE STATISTICS dbo.USR_AUDITLOG;

SELECT COUNT(*) AS TotalUsers FROM dbo.USR_DATA WITH (NOLOCK);
SELECT COUNT(*) AS TotalAuditLogs FROM dbo.USR_AUDITLOG WITH (NOLOCK);
GO
