CREATE OR ALTER PROCEDURE dbo.sspUSRDataDelete
  @ai_userid    INT,
  @abt_harddel  BIT = 0, -- 1: Hard Delete, 0: Soft Delete
  @ai_result    INT OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  SET @ai_result = 0;

  BEGIN TRY
    BEGIN TRAN;

    IF @abt_harddel = 1
    BEGIN
      DELETE FROM dbo.USR_HOBBYMAP WHERE iUSERID = @ai_userid;
      DELETE FROM dbo.USR_DATA     WHERE iUSERID = @ai_userid;

      SET @ai_result = @@ROWCOUNT;

      IF @ai_result > 0
        INSERT INTO dbo.USR_AUDITLOG(iUSERID, aAction, vaREMARKS)
        VALUES (@ai_userid, 'D', N'Hard Delete the user record');
    END
    ELSE
    BEGIN
      UPDATE dbo.USR_DATA
      SET btActive = 0, dtUpdated = GETDATE()
      WHERE iUSERID = @ai_userid AND btActive = 1;

      SET @ai_result = @@ROWCOUNT;

      IF @ai_result > 0
        INSERT INTO dbo.USR_AUDITLOG(iUSERID, aAction, vaREMARKS)
        VALUES (@ai_userid, 'D', N'Soft Delete (Deactivate) the user record');
    END

    COMMIT TRAN;
  END TRY
  BEGIN CATCH
    IF @@TRANCOUNT > 0
      ROLLBACK TRAN;

    SET @ai_result = -1;
    THROW;
  END CATCH
END
GO