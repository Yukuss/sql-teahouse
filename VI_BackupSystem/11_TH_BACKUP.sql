USE TeaHouseDB;
GO

DECLARE @WeekNum INT = DATEPART(WEEK, GETDATE());
DECLARE @BackupPath NVARCHAR(255);

IF (@WeekNum % 2 != 0)
    SET @BackupPath = 'C:\comeback\BaziDannyh\TeaHouse_Full_A.bak';
ELSE
    SET @BackupPath = 'C:\comeback\BaziDannyh\TeaHouse_Full_B.bak';

BACKUP DATABASE TeaHouseDB 
TO DISK = @BackupPath 
WITH FORMAT, MEDIANAME = 'TeaHouseFullBackup', NAME = 'Full Backup of TeaHouseDB';
GO