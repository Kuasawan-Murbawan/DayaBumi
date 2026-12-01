USE MerimenTrainDB;
GO

DECLARE
    @li_newuserid INT,
    @li_result    INT;

EXEC dbo.sspUSRDataInsert
    @as_name         = N'Test User One',
    @as_email        = N'test.user1@example.com',
    @as_passwdhash   = N'ef92b778bafe771e89245b89ecbc08a44a4e166c06659911881f383d4473e94f',
    @adt_dob         = '1996-05-15',
    @as_aboutme      = N'Testing stored procedure insert',
    @ai_profid       = 1,
    @as_ic           = N'960515145551',
    @asi_age         = 30,
    @aa_gender       = 'M',
    @ab_contactmask  = 3,
    @amn_expectedsal = 6000.00,
    @an_expyears     = 4.0,
    @ai_newuserid    = @li_newuserid OUTPUT,
    @ai_result       = @li_result OUTPUT;

SELECT @li_newuserid AS NewUserID, @li_result AS ResultCode;

SELECT TOP 5 iUSERID, vaNAME, vaEMAIL, bCONTACTMASK, mnEXPECTEDSAL, nEXPYEARS, btACTIVE
FROM dbo.USR_DATA WITH (NOLOCK)
ORDER BY iUSERID DESC;

SELECT TOP 5 iLOGID, iUSERID, aACTION, vaREMARKS, dtLOGGED
FROM dbo.USR_AUDITLOG WITH (NOLOCK)
ORDER BY iLOGID DESC;
GO