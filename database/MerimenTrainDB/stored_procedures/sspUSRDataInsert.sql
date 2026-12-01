
USE MerimentrainDB;
GO

CREATE OR ALTER PROCEDURE sspUSRDataInsert

  @as_name          NVARCHAR(255),
  @as_email         NVARCHAR(255),
  @as_passwdhash    NVARCHAR(255),
  @adt_dob          DATETIME,
  @as_aboutme       NVARCHAR(1000),
  @ai_profid        INT,
  @as_ic            NVARCHAR(12),
  @asi_age          SMALLINT,
  @aa_gender        CHAR(1),
  @ab_contactmask   INT,
  @amn_expectedsal  MONEY = 0,
  @an_expyears      NUMERIC(4,1) = 0.0,
  @ai_newuserid     INT OUTPUT,
  @ai_result        INT OUTPUT -- 1 is success, -1 is duplicated email

AS
BEGIN
  SET NOCOUNT ON; -- prevent "X rows affected"
  DECLARE @lb_exists BIT = 0;

-- CHECK FOR DUPLICATED EMAIL
  IF EXISTS(SELECT 1 FROM USR_DATA WITH (NOLOCK) WHERE vaEMAIL=@as_email AND btACTIVE=1)
    BEGIN
      SET @lb_exists = 1;
      SET @ai_newuserid = 0;
      SET @ai_result = -1;
      RETURN;
    END
    
  INSERT INTO dbo.USR_DATA (
      vaNAME, vaEMAIL, vaPASSWDHASH, dtDOB, vaABOUTME, iPROFID,
      vaIC, siAGE, aGENDER, bCONTACTMASK, mnEXPECTEDSAL, nEXPYEARS
  ) VALUES (
      @as_name, @as_email, @as_passwdhash, @adt_dob, @as_aboutme, @ai_profid,
       @as_ic, @asi_age, @aa_gender, @ab_contactmask, @amn_expectedsal, @an_expyears
  );

  SET @ai_newuserid = CAST(SCOPE_IDENTITY() AS INT);

  INSERT INTO dbo.USR_AUDITLOG(
    iUSERID, aACTION, vaREMARKS
  ) VALUES(
    @ai_newuserid, 'I', N'User registered via portal'
  );

  SET @ai_result = 1;

END
GO