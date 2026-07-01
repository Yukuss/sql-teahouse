<div align="center">
Выберите язык / Choose preferred language
    
[English](README.md) | <b>Русский</b>

</div>
<hr>

# SQL База данных чайного домика

Учебный проект базы данных для системы управления чайной, разработанный на Microsoft SQL Server.

## Технологии

- Microsoft SQL Server
- T-SQL

## Структура проекта

**I_Schema**
- `01_TH_Creation.sql` — создание таблиц и структуры базы данных
- `02_TH_INDEX.sql` — создание индексов для оптимизации запросов
- `03_TH_ViewsSequences.sql` — создание представлений и последовательностей

**II_Data**
- `04_TH_FILLDATA.sql` — заполнение таблиц тестовыми данными

**III_Programmability**
- `06_TH_TriggersProcedures.sql` — хранимые процедуры и триггеры
- `07_TH_JSON.sql` — работа с данными в формате JSON

**IV_Security**
- `05_TH_Roles.sql` — создание ролей и прав доступа

**V_TestSequences**
- `08_TH_Select.sql` — примеры SELECT-запросов
- `09_TH_RoleTest.sql` — тестирование прав ролей
- `10_TH_TryCatchTest.sql` — тестирование обработки ошибок (TRY-CATCH)
- `11_TH_Test.sql` — общие тесты функциональности

**VI_BackupSystem**
- `12_TH_JOB_DIFF_BACK.sql` — задания SQL Server Agent для дифференциального резервного копирования
- `13_TH_BACKUP.sql` — процедуры резервного копирования
