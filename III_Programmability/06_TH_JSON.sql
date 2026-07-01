CREATE OR ALTER PROCEDURE ExportTeaToJson_Clean
    @FilePath NVARCHAR(255)
AS
BEGIN
    DECLARE @JSON_Data NVARCHAR(MAX);
    DECLARE @FileHandle INT;
    DECLARE @ReturnCode INT;

    SELECT @JSON_Data = (
        SELECT 
            Id AS [ID], 
            TypeName AS [Name]
        FROM dbo.TeaTypes 
        FOR JSON PATH, ROOT('TeaCatalog')
    );

    IF @JSON_Data IS NULL SET @JSON_Data = '{"TeaCatalog": []}';

    EXEC @ReturnCode = sp_OACreate 'Scripting.FileSystemObject', @FileHandle OUTPUT;
    DECLARE @FileID INT;
    EXEC @ReturnCode = sp_OAMethod @FileHandle, 'CreateTextFile', @FileID OUTPUT, @FilePath, 1;
    EXEC @ReturnCode = sp_OAMethod @FileID, 'WriteLine', NULL, @JSON_Data;
    EXEC @ReturnCode = sp_OAMethod @FileID, 'Close';
    EXEC @ReturnCode = sp_OADestroy @FileHandle;

    PRINT 'Файл создан: ' + @FilePath;
END;
GO


-------------
EXEC ExportTeaToJson_Clean @FilePath = 'C:\comeback\BaziDannyh\tea_catalog2.json';
-------------

------------------------------------------------------------------------------------------
GO
CREATE OR ALTER PROCEDURE ImportTeaCatalog
    @FilePath NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @JsonData NVARCHAR(MAX);
        DECLARE @Sql NVARCHAR(MAX);

        SET @Sql = N'SELECT @JsonOut = BulkColumn FROM OPENROWSET(BULK ''' + @FilePath + ''', SINGLE_CLOB) AS j';
        EXEC sp_executesql @Sql, N'@JsonOut NVARCHAR(MAX) OUTPUT', @JsonOut = @JsonData OUTPUT;

        INSERT INTO dbo.TeaTypes (TypeName)
        SELECT src.[Name]
        FROM OPENJSON(@JsonData, '$.TeaCatalog')
        WITH (
            [Name] NVARCHAR(50) '$.Name'
        ) AS src
        WHERE NOT EXISTS (
            SELECT 1 FROM dbo.TeaTypes dest 
            WHERE dest.TypeName = src.[Name]
        );

        PRINT 'Импорт завершен. Новые сорта добавлены, существующие пропущены.';
    END TRY
    BEGIN CATCH
        PRINT 'ОШИБКА: ' + ERROR_MESSAGE();
    END CATCH
END;
GO

---------
EXEC ImportTeaCatalog @FilePath = 'C:\comeback\BaziDannyh\tea_catalog.json';
SELECT * FROM dbo.TeaTypes;