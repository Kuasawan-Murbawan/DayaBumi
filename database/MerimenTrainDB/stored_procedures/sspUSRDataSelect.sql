
-- Fetch Full profile using useriD

USE MerimenTrainDB;
GO

CREATE OR ALTER PROCEDURE dbo.sspUSRDataSelect
  @ai_userid INT
AS
BEGIN
  SET NOCOUNT ON;

  -- 1. FULL BIODATA JOIN PROFESSION
  SELECT         
        u.iUSERID, u.vaNAME, u.vaEMAIL, u.dtDOB, u.vaABOUTME,
        u.iPROFID, p.vaPROFNAME, u.vaIC, u.siAGE, u.aGENDER,
        u.bCONTACTMASK, u.mnEXPECTEDSAL, u.nEXPYEARS, u.btACTIVE,
        u.dtCREATED, u.dtUPDATED
  FROM dbo.USR_DATA U WITH (NOLOCK)
  LEFT JOIN dbo.USR_PROF p WITH (NOLOCK)
  ON u.iPROFID = p.iPROFID
  WHERE u.iUSERID = @ai_userid;

  -- 2. FULL HOBBIES

  SELECT m.iHOBBYID, h.vaHOBBYNAME, h.vaLOCATION 
  FROM dbo.USR_HOBBYMAP m WITH (NOLOCK)
  INNER JOIN dbo.USR_HOBBY h WITH (NOLOCK)
  ON m.iHOBBYID = h.iHOBBYID
  WHERE m.iUSERID = @ai_userid;

END
GO
