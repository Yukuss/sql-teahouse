USE TeaHouseDB;
GO
SET NOCOUNT ON;

-- Справочники
INSERT INTO EventStatuses (StatusName) VALUES ('Доступно'), ('Скрыто');
INSERT INTO BookingStatuses (StatusName) VALUES ('Новая'), ('Подтверждена'), ('Отменена');

INSERT INTO TeaTypes (TypeName) VALUES 
('Черный чай'), ('Зеленый чай'), ('Белый чай'), ('Желтый чай'), ('Улун'), 
('Пуэр'), ('Мятный чай'), ('Травяной сбор'), ('Бергамотовый чай'), ('Жасминовый чай'),
('Апельсиновый чай'), ('Имбирный чай'), ('Фруктовый чай'), ('Гречишный чай'), ('Каркаде'),
('Ромашковый чай'), ('Липовый чай'), ('Облепиховый чай'), ('Масала'), ('Матча');

-- Пользователи
DECLARE @j INT = 1;
WHILE @j <= 40 BEGIN
    DECLARE @Role NVARCHAR(20) = IIF(@j <= 20, 'клиент', 'мастер');
    -- Сделаем ПЕРВЫХ 10 клиентов "регулярными" (IsRegular = 1)
    DECLARE @IsReg BIT = IIF(@j <= 10, 1, 0);

    INSERT INTO Users (UserName, PasswordHash, Name, LastName, Email, Role, IsRegular) 
    VALUES ('danik'+CAST(@j AS NVARCHAR), 'pass123', 'daniel', 'kundelev'+CAST(@j AS NVARCHAR), 'danik'+CAST(@j AS NVARCHAR)+'@mail.ru', @Role, @IsReg);
    SET @j += 1;
END

-- Мастера
INSERT INTO TeaMasters (UserId, Bio) SELECT Id, 'Мастер чайных церемоний' FROM Users WHERE Role = 'мастер';

-- Группы
INSERT INTO CustomerGroups (GroupName) VALUES ('Элитный клуб'), ('Постоянные гости'), ('Мастера улуна');


EXEC AddMemberToGroup @GroupId = 1, @UserId = 1;
EXEC AddMemberToGroup @GroupId = 1, @UserId = 2;
EXEC AddMemberToGroup @GroupId = 2, @UserId = 3;
EXEC AddMemberToGroup @GroupId = 2, @UserId = 4;
EXEC AddMemberToGroup @GroupId = 3, @UserId = 5;
EXEC AddMemberToGroup @GroupId = 3, @UserId = 1;
EXEC AddMemberToGroup @GroupId = 3, @UserId = 9;



-- Расписание мастеров, События и Чаи
DECLARE @m INT = 1;
WHILE @m <= 20 BEGIN
    DECLARE @D1 INT = ABS(CHECKSUM(NEWID())) % 7 + 1;
    DECLARE @D2 INT = ((@D1 + 2) % 7) + 1; -- Гарантированно другой день

    INSERT INTO MasterSchedule (MasterId, DayOfWeek, StartTime, EndTime)
    VALUES (@m, @D1, '09:00', '14:00'), (@m, @D2, '15:00', '21:00');
    
    DECLARE @RndEvStat INT = ABS(CHECKSUM(NEWID())) % 2 + 1;
    INSERT INTO TeaEvents (Title, Description, Duration, Price, StatusId)
    VALUES ('Церемония '+CAST(@m AS NVARCHAR), 'Описание программы №'+CAST(@m AS NVARCHAR), 60, 1200, @RndEvStat);
    
    INSERT INTO EventTeas (EventId, TeaTypeId) VALUES (@m, ABS(CHECKSUM(NEWID())) % 20 + 1);
    SET @m += 1;
END

-- Сеансы и Бронирования
DECLARE @s INT = 1;
WHILE @s <= 20 BEGIN
    INSERT INTO Schedule (EventId, MasterId, DateTime, MaxParticipants)
    VALUES (@s, @s, DATEADD(day, @s, '2026-11-01 12:00'), 10);
    
    DECLARE @RndBkStat INT = ABS(CHECKSUM(NEWID())) % 3 + 1;
    DECLARE @RndClnt INT = ABS(CHECKSUM(NEWID())) % 20 + 1;
    -- Привязываем к группе только первое бронирование для теста
    DECLARE @GrpId INT = IIF(@s = 1, 1, NULL); 

    INSERT INTO Booking (UserId, ScheduleId, GroupId, PeopleCount, StatusId)
    VALUES (@RndClnt, @s, @GrpId, 1, @RndBkStat);
    
    SET @s += 1;
END

PRINT 'Успех';
SET NOCOUNT OFF;
GO