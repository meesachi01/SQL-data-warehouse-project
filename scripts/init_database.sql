
/*
=============================================================
Project: Data Warehouse
Script: init_database.sql
Purpose: Initialize the DataWarehouse database
Platform: Azure SQL Database
=============================================================
*/

IF NOT EXISTS (
    SELECT 1
    FROM sys.databases
    WHERE name = 'DataWarehouse'
)
BEGIN
    CREATE DATABASE DataWarehouse;
END;
GO
