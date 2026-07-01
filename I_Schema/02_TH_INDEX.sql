USE TeaHouseDB;
GO

INSERT INTO Users (UserName, PasswordHash, Name, LastName, Email, Role) 
VALUES ('SpeedTester', 'hash', 'Test', 'Testov', 'test_index@tea.ru', 'клиент');
DECLARE @UserId INT = SCOPE_IDENTITY();

INSERT INTO EventStatuses (StatusName) VALUES ('IndexTestEvent');
DECLARE @EvStatusId INT = SCOPE_IDENTITY();

INSERT INTO TeaEvents (Title, Description, Duration, Price, StatusId) 
VALUES ('Index Event', 'Desc', 60, 0, @EvStatusId);
DECLARE @EventId INT = SCOPE_IDENTITY();

INSERT INTO TeaMasters (UserId) VALUES (@UserId);
DECLARE @MasterId INT = SCOPE_IDENTITY();

INSERT INTO Schedule (EventId, MasterId, DateTime) 
VALUES (@EventId, @MasterId, GETDATE());
DECLARE @ScheduleId INT = SCOPE_IDENTITY();

INSERT INTO BookingStatuses (StatusName) VALUES ('IndexStatus');
DECLARE @StatusId INT = SCOPE_IDENTITY();

SET NOCOUNT ON;

BEGIN TRAN; 
DECLARE @i INT = 1;
DECLARE @TargetDate DATETIME;

WHILE @i <= 100000
BEGIN

    SET @TargetDate = DATEADD(MINUTE, -@i, GETDATE());
    
    INSERT INTO Booking (UserId, ScheduleId, PeopleCount, StatusId, CreatedAt)
    VALUES (@UserId, @ScheduleId, (@i % 5) + 1, @StatusId, @TargetDate);
    
    SET @i = @i + 1;
END;
COMMIT TRAN; 


-----------------------------------------------------
-----------------------------------------------------
-----------------------------------------------------

USE TeaHouseDB;
GO


CHECKPOINT; 
DBCC DROPCLEANBUFFERS; 
DBCC FREEPROCCACHE; 
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT * FROM Booking WHERE CreatedAt = '2026-04-26 02:41:27.257'; 
GO

SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO

------------------------------------------------------------------------------
------------------------------------------------------------------------------
------------------------------------------------------------------------------


CREATE NONCLUSTERED INDEX IX_Booking_CreatedAt ON Booking(CreatedAt);
GO


CHECKPOINT; 
DBCC DROPCLEANBUFFERS; 
GO

SET STATISTICS IO ON;
SELECT * FROM Booking WHERE CreatedAt = '2026-04-26 02:41:27.257'; 
SET STATISTICS IO OFF;
GO