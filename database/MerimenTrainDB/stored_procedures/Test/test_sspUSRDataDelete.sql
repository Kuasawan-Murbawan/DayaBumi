USE MerimenTrainDB;
GO

DECLARE
    @li_soft_userid INT = NULL,
    @li_hard_userid INT = NULL,
    @li_ins_result  INT = NULL,
    @li_del_result  INT = NULL,
    @li_profid      INT = 1;

-- =============================================
-- STEP 1: Create Account #1 via sspUSRDataInsert (for Soft Delete)
-- =============================================
EXEC dbo.sspUSRDataInsert
    @as_name        = N'Soft Delete Test User',
    @as_email       = N'soft.delete.test@example.com',
    @as_passwdhash  = N'test_hash_soft_123',
    @adt_dob        = '1996-03-10',
    @as_aboutme     = N'Temporary user for soft delete test',
    @ai_profid      = @li_profid,
    @as_ic          = N'960310101111',
    @asi_age        = 30,
    @aa_gender      = 'M',
    @ab_contactmask = 1,
    @amn_expectedsal= 5000.00,
    @an_expyears    = 4.0,
    @ai_newuserid   = @li_soft_userid OUTPUT,
    @ai_result      = @li_ins_result OUTPUT;

SELECT
    N'Create Soft-Delete User' AS StepName,
    @li_soft_userid           AS NewUserID,
    @li_ins_result           AS InsertResult;

-- =============================================
-- STEP 2: Create Account #2 via sspUSRDataInsert (for Hard Delete)
-- =============================================
EXEC dbo.sspUSRDataInsert
    @as_name        = N'Hard Delete Test User',
    @as_email       = N'hard.delete.test@example.com',
    @as_passwdhash  = N'test_hash_hard_456',
    @adt_dob        = '1997-07-22',
    @as_aboutme     = N'Temporary user for hard delete test',
    @ai_profid      = @li_profid,
    @as_ic          = N'970722102222',
    @asi_age        = 29,
    @aa_gender      = 'F',
    @ab_contactmask = 2,
    @amn_expectedsal= 5500.00,
    @an_expyears    = 3.5,
    @ai_newuserid   = @li_hard_userid OUTPUT,
    @ai_result      = @li_ins_result OUTPUT;

SELECT
    N'Create Hard-Delete User' AS StepName,
    @li_hard_userid           AS NewUserID,
    @li_ins_result           AS InsertResult;

-- Optional: Attach a hobby row to the hard-delete user to verify child cleanup
IF @li_hard_userid IS NOT NULL
   AND EXISTS (SELECT 1 FROM dbo.USR_HOBBY WITH (NOLOCK) WHERE iHOBBYID = 1)
BEGIN
    INSERT INTO dbo.USR_HOBBYMAP (iUSERID, iHOBBYID)
    VALUES (@li_hard_userid, 1);
END

-- =============================================
-- STEP 3: Test Soft Delete (@abt_harddel = 0)
-- =============================================
IF @li_soft_userid IS NOT NULL AND @li_soft_userid > 0
BEGIN
    SET @li_del_result = NULL;

    EXEC dbo.sspUSRDataDelete
        @ai_userid   = @li_soft_userid,
        @abt_harddel = 0,
        @ai_result   = @li_del_result OUTPUT;

    SELECT
        N'Soft Delete Execution' AS StepName,
        @li_soft_userid        AS TargetUserID,
        @li_del_result         AS DeleteResult;

    -- Confirm row still exists in USR_DATA with btACTIVE = 0
    SELECT iUSERID, vaNAME, vaEMAIL, btACTIVE, dtUPDATED
    FROM dbo.USR_DATA WITH (NOLOCK)
    WHERE iUSERID = @li_soft_userid;
END

-- =============================================
-- STEP 4: Test Hard Delete (@abt_harddel = 1)
-- =============================================
IF @li_hard_userid IS NOT NULL AND @li_hard_userid > 0
BEGIN
    SET @li_del_result = NULL;

    EXEC dbo.sspUSRDataDelete
        @ai_userid   = @li_hard_userid,
        @abt_harddel = 1,
        @ai_result   = @li_del_result OUTPUT;

    SELECT
        N'Hard Delete Execution' AS StepName,
        @li_hard_userid        AS TargetUserID,
        @li_del_result         AS DeleteResult;

    -- Confirm row and mapped hobbies are removed
    SELECT iUSERID, vaNAME, vaEMAIL, btACTIVE
    FROM dbo.USR_DATA WITH (NOLOCK)
    WHERE iUSERID = @li_hard_userid;

    SELECT iUSERID, iHOBBYID
    FROM dbo.USR_HOBBYMAP WITH (NOLOCK)
    WHERE iUSERID = @li_hard_userid;
END

-- =============================================
-- STEP 5: Verify Audit Log Entries ('D')
-- =============================================
SELECT TOP 10
    iUSERID, aACTION, vaREMARKS
FROM dbo.USR_AUDITLOG WITH (NOLOCK)
WHERE iUSERID IN (@li_soft_userid, @li_hard_userid)
ORDER BY 1 DESC;
GO