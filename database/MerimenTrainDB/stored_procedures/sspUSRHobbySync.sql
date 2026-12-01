USE MerimenTrainDB;

GO
  CREATE OR ALTER PROCEDURE sspUSRHobbySync 
  
    @ai_userid INT,
    @as_hobbyID NVARCHAR(255),      -- "12,3,5,14"
    @ai_result INT OUTPUT,          -- 1:success, -1: USER NOT FOUND, -2: hobby dont exist
    @as_errmsg NVARCHAR(255) OUTPUT 

  AS 
  BEGIN
    SET NOCOUNT ON;

    SET @as_errmsg = N'';

    DECLARE @li_currenthobby INT;
    DECLARE @li_counter INT = 1;
    DECLARE @li_maxcount INT;

    IF NOT EXISTS (
      SELECT 1
      FROM dbo.USR_DATA WITH (NOLOCK)
      WHERE iUSERID = @ai_userid
    ) 
    BEGIN
      SET @as_errmsg = N'User is not found';
      SET @ai_result = -1;
      RETURN;
    END 

    -- 1. Split the hobbies
    SELECT
      IDENTITY(INT, 1, 1) AS RowID,
      TRY_CAST(TRIM(value) AS INT) AS Item INTO #TempItems
    FROM
      STRING_SPLIT(@as_hobbyID, ',')
    WHERE
      TRY_CAST(TRIM(value) AS INT) IS NOT NULL; --Convert into integer

    SELECT  @li_maxcount = COUNT(*) FROM #TempItems;


      -- 2. Check if all hobbies exists
      IF EXISTS (
        SELECT 1
        FROM #TEMPITEMS t 
          LEFT JOIN dbo.USR_HOBBY h WITH (NOLOCK) ON t.Item = h.iHOBBYID
        WHERE
          h.iHobbyID IS NULL
      )
      BEGIN
        SET @as_errmsg = N'One or more selected hobbies do not exist';
        SET @ai_result = -2;
        DROP TABLE #TempItems;
      RETURN;

    END 
    
    -- 3. Loop thru each items and save
    WHILE @li_counter <= @li_maxcount BEGIN
    SELECT  @li_currenthobby = Item
    FROM  #TempItems
    WHERE RowID = @li_counter;

    -- we dont throw error here becuase we just skip duplicate, no need to stop execution
    IF NOT EXISTS (
      SELECT 1
      FROM dbo.USR_HOBBYMAP WITH (NOLOCK)
      WHERE
        iUSERID = @ai_userid
        AND iHOBBYID = @li_currenthobby
    ) 
    BEGIN
      INSERT INTO dbo.USR_HOBBYMAP(iUSERID, iHOBBYID)
      VALUES (@ai_userid, @li_currenthobby);
    END

    SET @li_counter = @li_counter + 1;
    END

    SET @ai_result = 1;

    DROP TABLE #TempItems;
END
GO