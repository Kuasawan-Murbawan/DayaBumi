USE MerimenTrainDB;
GO

DECLARE
    @li_result INT,
    @ls_errmsg NVARCHAR(255);

-- =============================================
-- TEST 1: User not found (expected @ai_result = -1)
-- =============================================

SET @li_result = NULL;
SET @ls_errmsg = NULL;

EXEC dbo.sspUSRHobbySync
    @ai_userid  = -999999,
    @as_hobbyID = N'1,2',
    @ai_result  = @li_result OUTPUT,
    @as_errmsg  = @ls_errmsg OUTPUT;

SELECT
    N'Test 1: Invalid User (-1)' AS TestCase,
    @li_result                   AS ResultCode,
    @ls_errmsg                   AS ErrorMsg;

-- =============================================
-- TEST 2: Hobby does not exist (expected @ai_result = -2)
-- Note: Only run if your procedure checks @ai_userid before
--       the loop, OR pass a valid @ai_userid (e.g., 1).
-- =============================================
SET @li_result = NULL;
SET @ls_errmsg = NULL;

EXEC dbo.sspUSRHobbySync
    @ai_userid  = 1,
    @as_hobbyID = N'999999,1',
    @ai_result  = @li_result OUTPUT,
    @as_errmsg  = @ls_errmsg OUTPUT;

SELECT
    N'Test 2: Missing Hobby (-2)' AS TestCase,
    @li_result                   AS ResultCode,
    @ls_errmsg                   AS ErrorMsg;

-- =============================================
-- TEST 3: Valid user + valid hobbies (expected @ai_result = 1)
-- Run twice to confirm duplicate hobby IDs are skipped cleanly.
-- =============================================
SET @li_result = NULL;
SET @ls_errmsg = NULL;

EXEC dbo.sspUSRHobbySync
    @ai_userid  = 1,
    @as_hobbyID = N'1,2',
    @ai_result  = @li_result OUTPUT,
    @as_errmsg  = @ls_errmsg OUTPUT;

SELECT
    N'Test 3a: Valid Sync Run 1 (1)' AS TestCase,
    @li_result                      AS ResultCode,
    @ls_errmsg                      AS ErrorMsg;

-- Repeat call to verify idempotency (no PK violation)
SET @li_result = NULL;
SET @ls_errmsg = NULL;

EXEC dbo.sspUSRHobbySync
    @ai_userid  = 1,
    @as_hobbyID = N'1,2',
    @ai_result  = @li_result OUTPUT,
    @as_errmsg  = @ls_errmsg OUTPUT;

SELECT
    N'Test 3b: Valid Sync Run 2 / Duplicate Skip (1)' AS TestCase,
    @li_result                                       AS ResultCode,
    @ls_errmsg                                       AS ErrorMsg;

-- Inspect resulting rows in USR_HOBBYMAP
SELECT
    iUSERID,
    iHOBBYID,
    dtASSIGNED
FROM dbo.USR_HOBBYMAP WITH (NOLOCK)
WHERE iUSERID = 1
ORDER BY iHOBBYID;
GO