USE TeaHouseDB;
GO

SELECT * FROM EventStatuses;
SELECT * FROM BookingStatuses;
SELECT * FROM TeaTypes;


SELECT * FROM Users;
SELECT * FROM TeaMasters;

SELECT * FROM TeaEvents;
SELECT * FROM MasterSchedule;
SELECT * FROM EventTeas;


SELECT * FROM Schedule;
SELECT * FROM Booking;

SELECT * FROM CustomerGroups;
SELECT * FROM GroupMembers;

SELECT 
    B.Id AS 'ID Брони',
    U.LastName + ' ' + U.Name AS 'Клиент',
    E.Title AS 'Назва',
    S.DateTime AS 'Дата/Время',
    B.PeopleCount AS 'Кол-во гостей',
    BS.StatusName AS 'Статус'
FROM Booking B
JOIN Users U ON B.UserId = U.Id
JOIN Schedule S ON B.ScheduleId = S.Id
JOIN TeaEvents E ON S.EventId = E.Id
JOIN BookingStatuses BS ON B.StatusId = BS.Id;
GO