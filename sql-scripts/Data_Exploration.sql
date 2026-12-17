-- =====================================================
-- Project: NovaMart Retail Analytics
-- Section: Data Exploration & Business Understanding
-- Tool: Microsoft SQL Server
-- =====================================================

USE NovaMart_Retail_Analytics;
GO

SELECT COUNT(*) AS Total_Returns
FROM dbo.Returns;

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT return_id) AS Unique_Return_IDs,
    COUNT(*) - COUNT(DISTINCT return_id) AS Duplicate_IDs
FROM dbo.Returns;


USE NovaMart_Retail_Analytics;
GO

SELECT
    t.name AS Table_Name,
    SUM(p.rows) AS Total_Rows
FROM sys.tables t
JOIN sys.partitions p
    ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;


SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT CustomerKey) AS Unique_CustomerKeys,
    COUNT(*) - COUNT(DISTINCT CustomerKey) AS Duplicate_Records
FROM Customers;


SELECT
    COUNT(*) AS Total_Records,
    COUNT(CustomerKey) AS Non_Null_CustomerKeys,
    COUNT(*) - COUNT(CustomerKey) AS Null_CustomerKeys
FROM Customers;


SELECT
    COUNT(*) AS Total_Records,
    COUNT(supplier_id) AS Non_Null_IDs,
    COUNT(DISTINCT supplier_id) AS Unique_Supplier_IDs,
    COUNT(*) - COUNT(DISTINCT supplier_id) AS Duplicate_IDs
FROM Supplier_Information;



SELECT
    COUNT(*) AS Total_Records,
    COUNT(product_id) AS Non_Null_Product_IDs,
    COUNT(supplier_id) AS Non_Null_Supplier_IDs,
    COUNT(DISTINCT CONCAT(product_id, '|', supplier_id))
        AS Unique_Mappings
FROM Product_Supplier_Map;




SELECT
    COUNT(*) AS Total_Records,
    COUNT(store_id) AS Non_Null_Store_IDs,
    COUNT(DISTINCT store_id) AS Unique_Stores,
    COUNT(month) AS Non_Null_Months,
    COUNT(DISTINCT month) AS Unique_Months
FROM Budget;


SELECT
    store_id,
    month,
    COUNT(*) AS Duplicate_Count
FROM Budget
GROUP BY store_id, month
HAVING COUNT(*) > 1;


SELECT
    b.store_id
FROM Budget b
LEFT JOIN Stores s
    ON b.store_id = s.StoreKey
WHERE s.StoreKey IS NULL
GROUP BY b.store_id;


SELECT
    s.StoreKey,
    s.Country,
    s.State
