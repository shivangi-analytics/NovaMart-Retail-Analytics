-- =====================================================
-- NOVAMART RETAIL ANALYTICS
-- DATABASE SETUP AND INITIAL VERIFICATION
-- =====================================================

-- 1. Create Database (only if it does not already exist)

IF DB_ID('NovaMart_Retail_Analytics') IS NULL
BEGIN
    CREATE DATABASE NovaMart_Retail_Analytics;
END;
GO

-- 2. Select Database

USE NovaMart_Retail_Analytics;
GO

-- 3. Verify Database Creation

SELECT
    name AS Database_Name
FROM sys.databases
WHERE name = 'NovaMart_Retail_Analytics';

-- 4. Check Current Database

SELECT
    DB_NAME() AS Current_Database;

-- 5. Check Total Tables

SELECT
    COUNT(*) AS Total_Tables
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

-- 6. Preview Customer Records

SELECT TOP 10 *
FROM dbo.Customers;

-- 7. Check Total Customers

SELECT
    COUNT(*) AS Total_Customers
FROM dbo.Customers;

-- 8. Preview Sales Records

SELECT TOP 10 *
FROM dbo.Sales;

-- 9. Check Total Sales Records

SELECT
    COUNT(*) AS Total_Sales_Records
FROM dbo.Sales;
GO
