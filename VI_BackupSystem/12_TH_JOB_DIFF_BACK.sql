-- через планировщик задач
USE TeaHouseDB;
GO

SET DATEFIRST 1; 

DECLARE @DayNum INT = DATEPART(WEEKDAY, GETDATE());
DECLARE @BackupPath NVARCHAR(255);

SET @BackupPath = 'C:\comeback\BaziDannyh\TeaHouse_Diff_Day' + CAST(@DayNum AS NVARCHAR(1)) + '.bak';

BACKUP DATABASE TeaHouseDB 
TO DISK = @BackupPath 
WITH DIFFERENTIAL, FORMAT, NAME = 'Daily Rotation Diff Backup';
GO