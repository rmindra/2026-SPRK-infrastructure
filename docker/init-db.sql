-- Init script untuk membuat database SPRK saat SQL Server container pertama kali start
-- File ini akan dijalankan otomatis oleh SQL Server container

IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'SPRK')
BEGIN
    CREATE DATABASE SPRK;
    PRINT 'Database SPRK created successfully.';
END
ELSE
BEGIN
    PRINT 'Database SPRK already exists.';
END
GO
