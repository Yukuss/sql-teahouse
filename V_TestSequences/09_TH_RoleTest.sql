EXECUTE AS USER = 'TestUser';
SELECT USER_NAME() AS 'хто я';

EXEC GetAvailableEvents @MaxPrice = 1999; 

BEGIN TRY
    EXEC AddOrUpdateEvent @Name = 'Взлом', @Info = '...', @TimeMins = 1, @Cost = 0, @Stat = 1;
END TRY
BEGIN CATCH
    PRINT 'Доступ заблокирован: ' + ERROR_MESSAGE();
END CATCH;

REVERT;
SELECT USER_NAME() AS 'хто я'; 