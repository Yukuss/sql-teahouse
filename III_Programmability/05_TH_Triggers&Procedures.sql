USE TeaHouseDB;
GO


CREATE TRIGGER CheckMasterOverlap
ON Schedule
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF EXISTS (
            SELECT 1 FROM inserted i
            JOIN Schedule s ON i.MasterId = s.MasterId AND i.Id <> s.Id
            JOIN TeaEvents e1 ON i.EventId = e1.Id
            JOIN TeaEvents e2 ON s.EventId = e2.Id
            WHERE i.DateTime < DATEADD(minute, e2.Duration, s.DateTime)
              AND DATEADD(minute, e1.Duration, i.DateTime) > s.DateTime
        )
        BEGIN
            THROW 50001, 'Ошибка: У мастера накладка в расписании (пересечение по времени)!', 1;
        END
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        DECLARE @Msg NVARCHAR(2048) = ERROR_MESSAGE();
        RAISERROR(@Msg, 16, 1);
    END CATCH
END;
GO

CREATE TRIGGER UpdateParticipantsCount
ON Booking
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        UPDATE s SET s.CurrentParticipants = s.CurrentParticipants + i.PeopleCount
        FROM Schedule s JOIN inserted i ON s.Id = i.ScheduleId;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        DECLARE @Msg NVARCHAR(2048) = ERROR_MESSAGE();
        RAISERROR(@Msg, 16, 1);
    END CATCH
END;
GO


CREATE PROCEDURE RegisterNewClient
    @Login NVARCHAR(50), @Pass NVARCHAR(255), @FirstName NVARCHAR(50), @LastName NVARCHAR(50), @Mail NVARCHAR(50)
AS BEGIN
    BEGIN TRY
        INSERT INTO Users (UserName, PasswordHash, Name, LastName, Email, Role)
        VALUES (@Login, @Pass, @FirstName, @LastName, @Mail, 'клиент');
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE GetAvailableEvents
    @MaxPrice DECIMAL(10,2) = 100000,
    @TitleFilter NVARCHAR(100) = '%'
AS BEGIN
    BEGIN TRY
        SELECT Title, Description, Duration, Price 
        FROM TeaEvents WHERE Price <= @MaxPrice AND Title LIKE @TitleFilter AND StatusId = 1;
    END TRY
    BEGIN CATCH
        PRINT 'Ошибка при поиске мероприятий.';
    END CATCH
END;
GO

CREATE PROCEDURE CreateNewBooking
    @UserId INT, @ScheduleId INT, @Count INT
AS BEGIN
    BEGIN TRY
        DECLARE @FreePlaces INT;
        SELECT @FreePlaces = MaxParticipants - CurrentParticipants FROM Schedule WHERE Id = @ScheduleId;
        
        IF (@Count <= @FreePlaces)
            INSERT INTO Booking (UserId, ScheduleId, PeopleCount, StatusId) VALUES (@UserId, @ScheduleId, @Count, 1);
        ELSE
            THROW 50002, 'Ошибка: Мест на этот сеанс больше нет.', 1;
    END TRY
    BEGIN CATCH
        SELECT ERROR_NUMBER() AS [ErrCode], ERROR_MESSAGE() AS [Message];
    END CATCH
END;
GO


CREATE PROCEDURE AddOrUpdateEvent
    @Name NVARCHAR(100), @Info NVARCHAR(MAX), @TimeMins INT, @Cost DECIMAL(10,2), @Stat INT
AS BEGIN
    BEGIN TRY
        INSERT INTO TeaEvents (Title, Description, Duration, Price, StatusId)
        VALUES (@Name, @Info, @TimeMins, @Cost, @Stat);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE ChangeBookingStatus
    @Id INT, @NewStatus INT
AS BEGIN
    BEGIN TRY
        UPDATE Booking SET StatusId = @NewStatus WHERE Id = @Id;
    END TRY
    BEGIN CATCH
        PRINT 'Не удалось обновить статус бронирования.';
    END CATCH
END;
GO

CREATE PROCEDURE AddCustomerGroup
    @GroupName NVARCHAR(100)
AS BEGIN
    BEGIN TRY
        INSERT INTO CustomerGroups (GroupName) VALUES (@GroupName);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE PROCEDURE SetMasterSchedule
    @EventId INT, @MasterId INT, @TimeDate DATETIME, @Limit INT
AS BEGIN
    BEGIN TRY
        INSERT INTO Schedule (EventId, MasterId, DateTime, MaxParticipants)
        VALUES (@EventId, @MasterId, @TimeDate, @Limit);
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS [SystemError];
    END CATCH
END;
GO

CREATE PROCEDURE AddMemberToGroup
    @GroupId INT,
    @UserId INT
AS BEGIN
    BEGIN TRY
        IF EXISTS (SELECT 1 FROM Users WHERE Id = @UserId AND Role = 'клиент' AND IsRegular = 1)
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM GroupMembers WHERE GroupId = @GroupId AND UserId = @UserId)
            BEGIN
                INSERT INTO GroupMembers (GroupId, UserId) VALUES (@GroupId, @UserId);
            END
            ELSE
                THROW 50003, 'Этот клиент уже состоит в данной группе.', 1;
        END
        ELSE
            THROW 50004, 'В группу можно добавлять только постоянных клиентов (IsRegular = 1).', 1;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS [GroupError];
    END CATCH
END;
GO

CREATE PROCEDURE BookGroupForEvent
    @GroupId INT,
    @ScheduleId INT
AS BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @GroupSize INT = (SELECT COUNT(*) FROM GroupMembers WHERE GroupId = @GroupId);
        IF @GroupSize = 0 THROW 50005, 'Группа пуста.', 1;

        DECLARE @FreePlaces INT;
        SELECT @FreePlaces = MaxParticipants - CurrentParticipants FROM Schedule WHERE Id = @ScheduleId;

        IF (@GroupSize > @FreePlaces)
        BEGIN
            DECLARE @ErrorMsg NVARCHAR(200) = N'Мест не хватит. Свободно: ' + CAST(@FreePlaces AS NVARCHAR) + N', в группе: ' + CAST(@GroupSize AS NVARCHAR);
            THROW 50006, @ErrorMsg, 1;
        END

        INSERT INTO Booking (UserId, ScheduleId, PeopleCount, StatusId)
        SELECT UserId, @ScheduleId, 1, 1 
        FROM GroupMembers 
        WHERE GroupId = @GroupId;

        PRINT 'Вся группа успешно записана.';
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS [BookingError];
    END CATCH
END;
GO
