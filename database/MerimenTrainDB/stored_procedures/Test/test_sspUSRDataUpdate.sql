USE MerimenTrainDB;
GO

-- =============================================
-- SETUP: Ensure you have a valid active user
-- Replace @li_test_userid if needed with an active
-- iUSERID and existing iPROFID from your tables.
-- =============================================
DECLARE
    @li_test_userid INT = 1,
    @li_profid      INT = 1,
    @li_result      INT;

-- Snapshot before update
SELECT
    iUSERID, vaNAME, dtDOB, vaABOUTME, iPROFID,
    vaIC, siAGE, aGENDER, bCONTACTMASK, mnEXPECTEDSAL,
    nEXPYEARS, btACTIVE, dtUPDATED
FROM dbo.USR_DATA WITH (NOLOCK)
WHERE iUSERID = @li_test_userid;

-- =============================================
-- TEST 1: Valid active user update (@ai_result = 1)
-- =============================================
SET @li_result = NULL;

EXEC dbo.sspUSRDataUpdate
    @ai_userid      = @li_test_userid,
    @as_name        = N'Jason Tan Updated',
    @adt_dob        = '1995-05-15',
    @as_aboutme     = N'Updated biodata profile via test script',
    @ai_profid      = @li_profid,
    @as_ic          = N'950515105555',
    @asi_age        = 31,
    @aa_gender      = 'M',
    @ab_contactmask = 3,
    @amn_expectedsal= 6500.00,
    @an_expyears    = 6.5,
    @ai_result      = @li_result OUTPUT;

SELECT
    N'Test 1: Active User Update' AS TestCase,
    @li_result                   AS ResultCode;

-- Verify updated row in USR_DATA
SELECT
    iUSERID, vaNAME, dtDOB, vaABOUTME, iPROFID,
    vaIC, siAGE, aGENDER, bCONTACTMASK, mnEXPECTEDSAL,
    nEXPYEARS, btACTIVE, dtUPDATED
FROM dbo.USR_DATA WITH (NOLOCK)
WHERE iUSERID = @li_test_userid;

-- Verify audit log entry ('U') was written
SELECT TOP 5
    iUSERID, aACTION, vaREMARKS
FROM dbo.USR_AUDITLOG WITH (NOLOCK)
WHERE iUSERID = @li_test_userid
ORDER BY 1 DESC;

-- =============================================
-- TEST 2: Non-existent user ID (@ai_result = 0)
-- =============================================
SET @li_result = NULL;

EXEC dbo.sspUSRDataUpdate
    @ai_userid      = -999999,
    @as_name        = N'Ghost User',
    @adt_dob        = '1995-05-15',
    @as_aboutme     = N'Should not update anything',
    @ai_profid      = @li_profid,
    @as_ic          = N'950515109999',
    @asi_age        = 31,
    @aa_gender      = 'M',
    @ab_contactmask = 1,
    @amn_expectedsal= 5000.00,
    @an_expyears    = 4.0,
    @ai_result      = @li_result OUTPUT;

SELECT
    N'Test 2: Non-Existent User' AS TestCase,
    @li_result                   AS ResultCode;

-- =============================================
-- TEST 3: Inactive user (btACTIVE = 0 -> @ai_result = 0)
-- Only run if have an inactive user or test toggle
-- =============================================
DECLARE @li_inactive_userid INT;
SELECT TOP 1 @li_inactive_userid = iUSERID
FROM dbo.USR_DATA WITH (NOLOCK)
WHERE btACTIVE = 0;

IF @li_inactive_userid IS NOT NULL
BEGIN
    SET @li_result = NULL;

    EXEC dbo.sspUSRDataUpdate
        @ai_userid      = @li_inactive_userid,
        @as_name        = N'Inactive Test',
        @adt_dob        = '1995-05-15',
        @as_aboutme     = N'Should not update inactive account',
        @ai_profid      = @li_profid,
        @as_ic          = N'950515108888',
        @asi_age        = 31,
        @aa_gender      = 'F',
        @ab_contactmask = 1,
        @amn_expectedsal= 4500.00,
        @an_expyears    = 3.0,
        @ai_result      = @li_result OUTPUT;

    SELECT
        N'Test 3: Inactive User' AS TestCase,
        @li_result              AS ResultCode;
END
ELSE
BEGIN
    SELECT N'Test 3: Skipped (no btACTIVE = 0 user found)' AS TestCase;
END
GO