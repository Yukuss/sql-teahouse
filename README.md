<div align="center">
Выберите язык / Choose preferred language
    
<b>English</b> | [Русский](README.ru.md)

</div>
<hr>

# SQL Tea House Database

An educational database project for Tea House management system built on Microsoft SQL Server.
## Technologies

- Microsoft SQL Server
- T-SQL

## Project Structure

I_Schema
- `01_TH_Creation.sql` — creating tables and database structure
- `02_TH_INDEX.sql` — creating indexes for query optimization
- `03_TH_ViewsSequences.sql` — creating views and sequences

II_Data
- `04_TH_FILLDATA.sql` — populating tables with test data

III_Programmability
- `06_TH_TriggersProcedures.sql` — stored procedures and triggers
- `07_TH_JSON.sql` — working with JSON data

IV_Security
- `05_TH_Roles.sql` — creating roles and access permissions

V_TestSequences
- `08_TH_Select.sql` — sample SELECT queries
- `09_TH_RoleTest.sql` — testing role permissions
- `10_TH_TryCatchTest.sql` — testing error handling (TRY-CATCH)
- `11_TH_Test.sql` — general functionality tests

VI_BackupSystem
- `12_TH_JOB_DIFF_BACK.sql` — SQL Server Agent jobs for differential backups
- `13_TH_BACKUP.sql` — backup procedures
