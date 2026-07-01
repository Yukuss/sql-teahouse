USE TeaHouseDB;
GO

PRINT '--- ТЕСТ 1: Ошибка триггера (Накладка у мастера) ---';
BEGIN TRY
    INSERT INTO Schedule (EventId, MasterId, DateTime, MaxParticipants)
    VALUES (1, 1, '2026-06-01 12:00:00', 10);
    
    INSERT INTO Schedule (EventId, MasterId, DateTime, MaxParticipants)
    VALUES (2, 1, '2026-06-01 12:15:00', 10); 
END TRY
BEGIN CATCH
    PRINT 'Поймали ошибку: ' + ERROR_MESSAGE();
END CATCH
GO

PRINT '--- ТЕСТ 2: Ошибка процедуры (Мест нет) ---';

EXEC CreateNewBooking @UserId = 1, @ScheduleId = 1, @Count = 1000;
GO

PRINT '--- ТЕСТ 3: Ошибка процедуры (Не регулярный клиент) ---';
BEGIN TRY
    UPDATE Users SET IsRegular = 0 WHERE Id = 1;
    EXEC AddMemberToGroup @GroupId = 1, @UserId = 1;
END TRY
BEGIN CATCH
    PRINT 'Поймали ошибку: ' + ERROR_MESSAGE();
END CATCH
GO

PRINT '--- ТЕСТ 4: Системная ошибка (Дубликат логина) ---';
BEGIN TRY
    EXEC RegisterNewClient 'test_user', 'pass', 'Ivan', 'Ivanov', 'ivan@mail.ru';
    EXEC RegisterNewClient 'test_user', 'pass', 'Petr', 'Petrov', 'petr@mail.ru';
END TRY
BEGIN CATCH
    SELECT 
        ERROR_NUMBER() AS [System_Error_Code], 
        ERROR_MESSAGE() AS [Friendly_Message];
END CATCH
GO

PRINT '--- ТЕСТ 5: Успешный вызов процедуры с Sequence ---';
-- Просто проверка, что после всех ошибок нормальный код работает
EXEC GetTicketForBooking @BookingId = 1;
GO