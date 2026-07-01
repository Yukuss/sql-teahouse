USE TeaHouseDB;
GO


-- событие, мастер и наличие свободных мест.
CREATE OR ALTER VIEW AvailableSessions AS
SELECT 
    S.Id AS SessionId,
    E.Title AS EventTitle,
    E.Duration AS [Duration_Min],
    E.Price,
    U.Name + ' ' + U.LastName AS MasterName,
    S.DateTime AS [StartAt],
    S.MaxParticipants - S.CurrentParticipants AS FreeSeats,
    CASE 
        WHEN S.CurrentParticipants >= S.MaxParticipants THEN N'Мест нет'
        ELSE N'Доступно'
    END AS [Status]
FROM Schedule S
JOIN TeaEvents E ON S.Id = E.Id
JOIN TeaMasters M ON S.MasterId = M.Id
JOIN Users U ON M.UserId = U.Id
WHERE E.StatusId = 1; 
GO


-- кто, куда и в составе какой группы записался.
CREATE OR ALTER VIEW DetailedBookings AS
SELECT 
    B.Id AS BookingId,
    U.LastName + ' ' + U.Name AS ClientName,
    U.Email AS ClientEmail,
    E.Title AS EventTitle,
    S.DateTime AS EventDate,
    B.PeopleCount,
    BS.StatusName AS BookingStatus,
    ISNULL(CG.GroupName, N'Индивидуально') AS GroupName
FROM Booking B
JOIN Users U ON B.UserId = U.Id
JOIN Schedule S ON B.ScheduleId = S.Id
JOIN TeaEvents E ON S.EventId = E.Id
JOIN BookingStatuses BS ON B.StatusId = BS.Id
LEFT JOIN CustomerGroups CG ON B.GroupId = CG.Id;
GO

-- каталог чая
CREATE OR ALTER VIEW TeaMenu AS
SELECT TypeName FROM TeaTypes;
GO

SELECT * FROM AvailableSessions;
SELECT * FROM DetailedBookings;
SELECT * FROM TeaMenu;


--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------

CREATE SEQUENCE OrderNo START WITH 1000 INCREMENT BY 1;

CREATE SEQUENCE CardNumber
    START WITH 50000
    INCREMENT BY 10;
GO

CREATE SEQUENCE EntryQueue
    START WITH 1
    INCREMENT BY 1
    MAXVALUE 100
    CYCLE;
GO

SELECT 
    NEXT VALUE FOR CardNumber AS [Номер карты],
    NEXT VALUE FOR EntryQueue AS [Место в очереди];

GO

	CREATE PROCEDURE GetTicketForBooking
    @BookingId INT
AS
BEGIN
    DECLARE @Ticket INT = NEXT VALUE FOR OrderNo;
    
    SELECT 
        @Ticket AS [CheckNumber],
        U.Name + ' ' + U.LastName AS [Client],
        E.Title AS [Event],
        B.PeopleCount
    FROM Booking B
    JOIN Users U ON B.UserId = U.Id
    JOIN Schedule S ON B.ScheduleId = S.Id
    JOIN TeaEvents E ON S.EventId = E.Id
    WHERE B.Id = @BookingId;
END;
GO

EXEC GetTicketForBooking @BookingId = 1