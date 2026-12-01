
USE MerimenTrainDB;
GO

CREATE OR ALTER PROCEDURE sspUSRHobbySync
  @ai_userid  INT,
  @as_hobbyID NVARCHAR(255), -- "12,3,5,14"
  @ai_result  INT OUTPUT

AS 
BEGIN

  SET NOCOUNT ON;
  DECLARE @li_currenthobby  INT;
  DECLARE @si_counter       INT = 1;
  DECLARE @si_maxcount      INT;

  -- 1. Split the hobbies
  SELECT 
	  IDENTITY(INT, 1,1) AS RowID,
	  TRY_CAST(TRIM(value) AS INT) AS Item
	INTO #TempItems
	FROM STRING_SPLIT(@as_hobbyID, ',')
	WHERE TRY_CAST(TRIM(value) AS INT) IS NOT NULL; --Convert into integer

  SELECT @si_maxcount = COUNT(*) FROM #TempItems;

  -- 2. Loop thru each items
  WHILE @si_counter <= @si_maxcount
  BEGIN
    SELECT @li_currenthobby = Item
    FROM #TempItems
    WHERE RowID = @si_counter;

    IF NOT EXISTS (SELECT 1 FROM dbo.USR_HOBBYMAP WITH (NOLOCK) WHERE iUSERID=@ai_userid AND iHOBBYID=@li_currenthobby)
      BEGIN
        INSERT INTO dbo.USR_HOBBYMAP(iUSERID, iHOBBYID) 
        VALUES(@ai_userid, @li_currenthobby) ;
      END

    SET @si_counter = @si_counter + 1;
  END
  

  SET @ai_result = 1;

  DROP TABLE #TempItems;

END
