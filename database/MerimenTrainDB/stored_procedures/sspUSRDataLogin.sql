
-- Authenticate User and retrieve minimal info

USE MerimenTrainDB;
GO

CREATE OR ALTER PROCEDURE dbo.sspUSRDataLogin
  @as_email NVARCHAR(255)

  AS 
  BEGIN

  SET NOCOUNT ON;
  SELECT iUSERID, vaName, vaEmail, vaPasswdHash, btActive
  FROM dbo.USR_DATA WITH (NOLOCK)
  WHERE vaEmail = TRIM(@as_email);

  END
GO

-- TODO: Handling btActive = 0 and non-existent emails in ColdFusion:

