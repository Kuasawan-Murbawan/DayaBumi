-- Update User Profile
CREATE OR ALTER PROCEDURE dbo.sspUSRDataUpdate
    @ai_userid       INT,
    @as_name         NVARCHAR(255),
    @adt_dob         DATETIME,
    @as_aboutme      NVARCHAR(1000),
    @ai_profid       INT,
    @as_ic           NVARCHAR(12),
    @asi_age         SMALLINT,
    @aa_gender       CHAR(1),
    @ab_contactmask  INT,
    @amn_expectedsal MONEY,
    @an_expyears     NUMERIC(4,1),
    @ai_result       INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @ldt_now DATETIME = GETDATE();

    BEGIN TRY
        BEGIN TRAN
            UPDATE dbo.USR_DATA
            SET vaNAME        = @as_name,
                dtDOB         = @adt_dob,
                vaABOUTME     = @as_aboutme,
                iPROFID       = @ai_profid,
                vaIC          = @as_ic,
                siAGE         = @asi_age,
                aGENDER       = @aa_gender,
                bCONTACTMASK  = @ab_contactmask,
                mnEXPECTEDSAL = @amn_expectedsal,
                nEXPYEARS     = @an_expyears,
                dtUPDATED     = @ldt_now
            WHERE iUSERID = @ai_userid AND btACTIVE = 1;

            SET @ai_result = @@ROWCOUNT;

            -- Populate AUDIT LOG table
            
            IF @ai_result > 0
            BEGIN
                INSERT INTO dbo.USR_AUDITLOG (iUSERID, aACTION, vaREMARKS)
                VALUES (@ai_userid, 'U', N'Profile updated by user');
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