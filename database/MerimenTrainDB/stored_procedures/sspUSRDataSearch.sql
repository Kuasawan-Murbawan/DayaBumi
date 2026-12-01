
-- SEARCH THRU FILTER (by ID, ProfessionID, Name)

USE MerimenTrainDB;
GO

CREATE OR ALTER PROCEDURE dbo.sspUSRDataSearch
  @ai_userid  INT = NULL,
  @as_name    NVARCHAR(255) = NULL,
  @ai_profid  INT = NULL,
  @abt_active BIT = 1

  AS 
  BEGIN

  SET NOCOUNT ON;
  SELECT TOP 100
    u.iUSERID, u.vaNAME, u.vaEMAIL, p.iPROFID, p.vaPROFNAME,
    u.siAGE, u.aGENDER, u.mnEXPECTEDSAL, u.btACTIVE, u.dtCREATED
  FROM dbo.USR_DATA u  WITH (NOLOCK)
  LEFT JOIN dbo.USR_PROF p WITH (NOLOCK)
  ON u.iPROFID = p.iPROFID
  WHERE u.btActive = @abt_active
    AND (@ai_userid IS NULL OR u.iUSERID=@ai_userid)
    AND (@ai_profid IS NULL OR u.iPROFID=@ai_profid)
    AND (@as_name IS NULL OR u.vaNAME LIKE N'%' + @as_name + N'%')
  ORDER BY u.iUSERID DESC;

  END
GO



