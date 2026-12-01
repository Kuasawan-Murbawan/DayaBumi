USE MerimenTrainDB;
GO

-- =============================================
-- TEST 1: Default filters (active = 1, all other filters NULL)
-- =============================================
EXEC dbo.sspUSRDataSearch;

-- =============================================
-- TEST 2: Filter by User ID (@ai_userid)
-- =============================================
EXEC dbo.sspUSRDataSearch
    @ai_userid  = 1,
    @as_name    = NULL,
    @ai_profid  = NULL,
    @abt_active = 1;

-- =============================================
-- TEST 3: Filter by Profession ID (@ai_profid)
-- =============================================
EXEC dbo.sspUSRDataSearch
    @ai_userid  = NULL,
    @as_name    = NULL,
    @ai_profid  = 1,
    @abt_active = 1;

-- =============================================
-- TEST 4: Filter by partial Name (@as_name)
-- =============================================
EXEC dbo.sspUSRDataSearch
    @ai_userid  = NULL,
    @as_name    = N'Jason',
    @ai_profid  = NULL,
    @abt_active = 1;

-- =============================================
-- TEST 5: Combined filters (Profession ID + partial Name)
-- =============================================
EXEC dbo.sspUSRDataSearch
    @ai_userid  = NULL,
    @as_name    = N'Tan',
    @ai_profid  = 6,
    @abt_active = 1;

-- =============================================
-- TEST 6: Inactive users (@abt_active = 0)
-- =============================================
EXEC dbo.sspUSRDataSearch
    @ai_userid  = NULL,
    @as_name    = NULL,
    @ai_profid  = NULL,
    @abt_active = 0;
GO