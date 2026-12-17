-- =====================================================
-- NOVAMART RETAIL ANALYTICS
-- DATA QUALITY VALIDATION AND INVESTIGATION
-- =====================================================
-- Database: NovaMart_Retail_Analytics
-- Purpose:
--   1. Validate Sales delivery dates, quantities and key fields.
--   2. Check Products cost/price completeness and validity.
--   3. Validate Sales-to-Products, Customers and Stores relationships.
--   4. Investigate customer missing values and suspicious field shifts.

USE NovaMart_Retail_Analytics;
GO

SELECT
    S.StoreKey,
    ST.Country,
    ST.State,
    COUNT(*) AS TotalSales,

    SUM(CASE
        WHEN S.Delivery_Date IS NULL
        THEN 1 ELSE 0
    END) AS MissingDelivery,

    CAST(
        SUM(CASE
            WHEN S.Delivery_Date IS NULL
            THEN 1.0 ELSE 0
        END) * 100.0 / COUNT(*)
        AS DECIMAL(10,2)
    ) AS MissingDeliveryPercentage

FROM Sales S
LEFT JOIN Stores ST
    ON S.StoreKey = ST.StoreKey

GROUP BY
    S.StoreKey,
    ST.Country,
    ST.State

ORDER BY MissingDeliveryPercentage DESC;


select top 20 *
from Sales
where Delivery_Date is not null


SELECT
    StoreKey,
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Delivery_Date IS NULL
        THEN 1 ELSE 0
    END) AS NullDeliveryDates,

    SUM(CASE
        WHEN Delivery_Date IS NOT NULL
        THEN 1 ELSE 0
    END) AS AvailableDeliveryDates

FROM Sales
GROUP BY StoreKey
ORDER BY StoreKey;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN Order_Date IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderDate,

    SUM(CASE WHEN CustomerKey IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomer,

    SUM(CASE WHEN StoreKey IS NULL
        THEN 1 ELSE 0 END) AS MissingStore,

    SUM(CASE WHEN ProductKey IS NULL
        THEN 1 ELSE 0 END) AS MissingProduct,

    SUM(CASE WHEN Quantity IS NULL
        THEN 1 ELSE 0 END) AS MissingQuantity,

    SUM(CASE WHEN Currency_Code IS NULL
        THEN 1 ELSE 0 END) AS MissingCurrency



FROM Sales;

SELECT
    Order_Number,
    Line_Item,
    COUNT(*) AS DuplicateCount
FROM Sales
GROUP BY
    Order_Number,
    Line_Item
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Quantity = 0
        THEN 1 ELSE 0
    END) AS ZeroQuantity,

    SUM(CASE
        WHEN Quantity < 0
        THEN 1 ELSE 0
    END) AS NegativeQuantity,

    MIN(Quantity) AS MinimumQuantity,
    MAX(Quantity) AS MaximumQuantity

FROM Sales;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Delivery_Date < Order_Date
        THEN 1 ELSE 0
    END) AS InvalidDeliveryDates,

    SUM(CASE
        WHEN Delivery_Date = Order_Date
        THEN 1 ELSE 0
    END) AS SameDayDelivery,

    SUM(CASE
        WHEN Delivery_Date > Order_Date
        THEN 1 ELSE 0
    END) AS ValidLaterDelivery

FROM Sales
WHERE Delivery_Date IS NOT NULL;


SELECT TOP 20
    Order_Number,
    Line_Item,
    Order_Date,
    Delivery_Date,
    StoreKey,
    CustomerKey,
    ProductKey,
    DATEDIFF(
        DAY,
        Order_Date,
        Delivery_Date
    ) AS DeliveryDays

FROM Sales

WHERE Delivery_Date < Order_Date

ORDER BY Order_Date;

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Sales'
AND COLUMN_NAME IN (
    'Order_Date',
    'Delivery_Date'
);

GO

 SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Sales'
ORDER BY ORDINAL_POSITION;

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Products'
ORDER BY ORDINAL_POSITION;

GO

SELECT
    COUNT(*) AS TotalProducts,

    SUM(CASE WHEN ProductKey IS NULL
        THEN 1 ELSE 0 END) AS MissingProductKey,

    SUM(CASE WHEN Product_Name IS NULL
        THEN 1 ELSE 0 END) AS MissingProductName,

    SUM(CASE WHEN Brand IS NULL
        THEN 1 ELSE 0 END) AS MissingBrand,

    SUM(CASE WHEN Unit_Cost_USD IS NULL
        THEN 1 ELSE 0 END) AS MissingCost,

    SUM(CASE WHEN Unit_Price_USD IS NULL
        THEN 1 ELSE 0 END) AS MissingPrice,

    SUM(CASE WHEN Category IS NULL
        THEN 1 ELSE 0 END) AS MissingCategory

FROM Products;
SELECT
    ProductKey,
    Product_Name,
    Brand,
    Unit_Cost_USD,
    Unit_Price_USD,
    Category,
    Subcategory
FROM Products
WHERE Unit_Cost_USD IS NULL;


GO

SELECT
    COUNT(*) AS TotalProducts,

    SUM(CASE
        WHEN Unit_Price_USD <= 0
        THEN 1 ELSE 0
    END) AS InvalidSellingPrice,

    SUM(CASE
        WHEN Unit_Cost_USD <= 0
        THEN 1 ELSE 0
    END) AS InvalidCost,

    SUM(CASE
        WHEN Unit_Cost_USD > Unit_Price_USD
        THEN 1 ELSE 0
    END) AS CostHigherThanPrice,

    SUM(CASE
        WHEN Unit_Cost_USD IS NULL
        THEN 1 ELSE 0
    END) AS MissingCost

FROM Products;

SELECT
    ProductKey,
    COUNT(*) AS DuplicateCount
FROM Products
GROUP BY ProductKey
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;


GO

SELECT TOP 20
    S.Order_Number,
    S.Order_Date,
    S.ProductKey,
    P.Product_Name,
    P.Brand,
    P.Category,
    S.Quantity,
    P.Unit_Price_USD,

    S.Quantity * P.Unit_Price_USD
        AS Revenue_USD,

    S.Quantity * P.Unit_Cost_USD
        AS Total_Cost_USD

FROM Sales S

INNER JOIN Products P
    ON S.ProductKey = P.ProductKey

ORDER BY S.Order_Number;


SELECT
    COUNT(*) AS TotalSalesRecords,

    SUM(S.Quantity * P.Unit_Price_USD)
        AS TotalRevenueUSD,

    SUM(
        CASE
            WHEN P.Unit_Cost_USD IS NOT NULL
            THEN S.Quantity * P.Unit_Cost_USD
            ELSE 0
        END
    ) AS TotalKnownCostUSD,

    SUM(
        CASE
            WHEN P.Unit_Cost_USD IS NOT NULL
            THEN S.Quantity *
                 (P.Unit_Price_USD - P.Unit_Cost_USD)
            ELSE 0
        END
    ) AS GrossProfitOnKnownCostUSD,

    SUM(
        CASE
            WHEN P.Unit_Cost_USD IS NULL
            THEN 1 ELSE 0
        END
    ) AS MissingCostSalesLines

FROM Sales S
INNER JOIN Products P
    ON S.ProductKey = P.ProductKey;


    SELECT
    ST.Country,
    COUNT(*) AS TotalSalesRecords,
    SUM(S.Quantity) AS TotalQuantity,
    SUM(S.Quantity * P.Unit_Price_USD)
        AS TotalRevenueUSD

FROM Sales S

INNER JOIN Products P
    ON S.ProductKey = P.ProductKey

LEFT JOIN Stores ST
    ON S.StoreKey = ST.StoreKey

GROUP BY ST.Country

ORDER BY TotalRevenueUSD DESC;

SELECT
    ProductKey,
    Product_Name,
    Brand,
    Unit_Cost_USD,
    Unit_Price_USD,
    Category,
    Subcategory
FROM Products
WHERE Unit_Cost_USD IS NULL;


SELECT
    Brand,
    Category,
    Subcategory,
    COUNT(*) AS TotalProducts,
    MIN(Unit_Cost_USD) AS MinimumCost,
    MAX(Unit_Cost_USD) AS MaximumCost,
    AVG(Unit_Cost_USD) AS AverageCost

FROM Products

WHERE Unit_Cost_USD IS NOT NULL
  AND Subcategory = 'Refrigerators'

GROUP BY
    Brand,
    Category,
    Subcategory

ORDER BY Brand;

SELECT
    P.ProductKey,
    P.Product_Name,
    P.Brand,
    COUNT(*) AS SalesRecords,
    SUM(S.Quantity) AS TotalQuantitySold,
    SUM(S.Quantity * P.Unit_Price_USD)
        AS TotalRevenueUSD

FROM Products P

INNER JOIN Sales S
    ON P.ProductKey = S.ProductKey

WHERE P.Unit_Cost_USD IS NULL

GROUP BY
    P.ProductKey,
    P.Product_Name,
    P.Brand

ORDER BY TotalRevenueUSD DESC;


SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN Order_Number IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderNumber,

    SUM(CASE WHEN ProductKey IS NULL
        THEN 1 ELSE 0 END) AS MissingProductKey,

    SUM(CASE WHEN CustomerKey IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomerKey,

    SUM(CASE WHEN StoreKey IS NULL
        THEN 1 ELSE 0 END) AS MissingStoreKey,

    SUM(CASE WHEN Quantity IS NULL
        THEN 1 ELSE 0 END) AS MissingQuantity

FROM Sales;


SELECT
    Order_Number,
    Line_Item,
    COUNT(*) AS DuplicateCount
FROM Sales
GROUP BY
    Order_Number,
    Line_Item
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;



SELECT
    Order_Number,
    Line_Item,
    COUNT(*) AS DuplicateCount
FROM Sales
GROUP BY
    Order_Number,
    Line_Item
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Quantity = 0
        THEN 1 ELSE 0
    END) AS ZeroQuantity,

    SUM(CASE
        WHEN Quantity < 0
        THEN 1 ELSE 0
    END) AS NegativeQuantity,

    SUM(CASE
        WHEN Quantity > 0
        THEN 1 ELSE 0
    END) AS ValidQuantity

FROM Sales;

SELECT
    Currency_Code,
    COUNT(*) AS TotalRecords
FROM Sales
GROUP BY Currency_Code
ORDER BY TotalRecords DESC;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Currency_Code IS NULL
        THEN 1 ELSE 0
    END) AS MissingCurrency,

    SUM(CASE
        WHEN LTRIM(RTRIM(Currency_Code)) = ''
        THEN 1 ELSE 0
    END) AS BlankCurrency

FROM Sales;

SELECT DISTINCT Currency_Code
FROM Sales
WHERE Currency_Code NOT IN
('USD', 'EUR', 'GBP', 'CAD', 'AUD');

-- Revenue validation is performed below by joining Sales to Products,
-- because Unit_Price_USD is stored in dbo.Products, not dbo.Sales.



SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN S.Quantity * P.Unit_Price_USD < 0
        THEN 1 ELSE 0
    END) AS NegativeRevenue,

    SUM(CASE
        WHEN P.Unit_Price_USD IS NULL
        THEN 1 ELSE 0
    END) AS MissingUnitPrice

FROM Sales S
INNER JOIN Products P
    ON S.ProductKey = P.ProductKey;

    SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Order_Date IS NULL
        THEN 1 ELSE 0
    END) AS MissingOrderDate,

    SUM(CASE
        WHEN Order_Date > GETDATE()
        THEN 1 ELSE 0
    END) AS FutureOrderDate

FROM Sales;

SELECT
    Order_Number,
    Line_Item,
    COUNT(*) AS DuplicateCount
FROM Sales
GROUP BY
    Order_Number,
    Line_Item
HAVING COUNT(*) > 1
ORDER BY DuplicateCount DESC;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN P.ProductKey IS NULL
        THEN 1 ELSE 0
    END) AS InvalidProductKey,

    SUM(CASE
        WHEN C.CustomerKey IS NULL
        THEN 1 ELSE 0
    END) AS InvalidCustomerKey,

    SUM(CASE
        WHEN ST.StoreKey IS NULL
        THEN 1 ELSE 0
    END) AS InvalidStoreKey

FROM Sales S

LEFT JOIN Products P
    ON S.ProductKey = P.ProductKey

LEFT JOIN Customers C
    ON S.CustomerKey = C.CustomerKey

LEFT JOIN Stores ST
    ON S.StoreKey = ST.StoreKey;


    SELECT
    COUNT(*) AS TotalCustomers,

    SUM(CASE
        WHEN CustomerKey IS NULL THEN 1
        ELSE 0
    END) AS MissingCustomerKey,

    (
        SELECT COUNT(*)
        FROM (
            SELECT CustomerKey
            FROM Customers
            GROUP BY CustomerKey
            HAVING COUNT(*) > 1
        ) AS D
    ) AS DuplicateCustomerKeys

FROM Customers;


select top 10* from Customers

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN Gender IS NULL OR LTRIM(RTRIM(Gender)) = '' THEN 1 ELSE 0 END) AS MissingGender,

    SUM(CASE WHEN Name IS NULL OR LTRIM(RTRIM(Name)) = '' THEN 1 ELSE 0 END) AS MissingName,

    SUM(CASE WHEN City IS NULL OR LTRIM(RTRIM(City)) = '' THEN 1 ELSE 0 END) AS MissingCity,

    SUM(CASE WHEN State_Code IS NULL OR LTRIM(RTRIM(State_Code)) = '' THEN 1 ELSE 0 END) AS MissingStateCode,

    SUM(CASE WHEN State IS NULL OR LTRIM(RTRIM(State)) = '' THEN 1 ELSE 0 END) AS MissingState,

    SUM(CASE WHEN Zip_Code IS NULL OR LTRIM(RTRIM(Zip_Code)) = '' THEN 1 ELSE 0 END) AS MissingZipCode,

    SUM(CASE WHEN Country IS NULL OR LTRIM(RTRIM(Country)) = '' THEN 1 ELSE 0 END) AS MissingCountry,

    SUM(CASE WHEN Continent IS NULL OR LTRIM(RTRIM(Continent)) = '' THEN 1 ELSE 0 END) AS MissingContinent,

    SUM(CASE WHEN Birthday IS NULL THEN 1 ELSE 0 END) AS MissingBirthday

FROM Customers;


SELECT
    CustomerKey,
    Name,
    City,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE Continent IS NULL
   OR Birthday IS NULL;

   SELECT
    CustomerKey,
    Name,
    City,
    State,
    Country,
    Continent
FROM Customers
WHERE Continent IS NULL;


-- REVIEW ONLY: Original manual update disabled to prevent unintended data changes.
-- UPDATE Customers SET Continent = 'Europe' WHERE CustomerKey = 670996 AND Continent IS NULL;

SELECT *
FROM Customers
WHERE CustomerKey = 670996;


SELECT
    Country,
    COUNT(*) AS MissingBirthdayCount
FROM Customers
WHERE Birthday IS NULL
GROUP BY Country
ORDER BY MissingBirthdayCount DESC;


SELECT
    CustomerKey,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE CustomerKey = 670996;


-- REVIEW ONLY: Conflicting original manual update disabled to prevent unintended data changes.
-- UPDATE Customers SET Continent = NULL WHERE CustomerKey = 670996;


SELECT *
FROM Customers
WHERE CustomerKey = 670996;

SELECT
    Gender,
    Name,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday,
    COUNT(*) AS DuplicateCount
FROM Customers
GROUP BY
    Gender,
    Name,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
HAVING COUNT(*) > 1;

SELECT
    Gender,
    COUNT(*) AS TotalRecords
FROM Customers
GROUP BY Gender
ORDER BY TotalRecords DESC;

SELECT
    COUNT(*) AS TotalCustomers,

    COUNT(Birthday) AS ValidBirthdayRecords,

    SUM(CASE
        WHEN Birthday IS NULL THEN 1
        ELSE 0
    END) AS MissingBirthdays,

    SUM(CASE
        WHEN Birthday > GETDATE() THEN 1
        ELSE 0
    END) AS FutureBirthdays,

    MIN(Birthday) AS EarliestBirthday,

    MAX(Birthday) AS LatestBirthday

FROM Customers;

SELECT
    SUM(CASE WHEN Gender IS NULL THEN 1 ELSE 0 END) AS MissingGender,
    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS MissingCity,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS MissingCountry,
    SUM(CASE WHEN State IS NULL THEN 1 ELSE 0 END) AS MissingState,
    SUM(CASE WHEN Zip_Code IS NULL THEN 1 ELSE 0 END) AS MissingZipCode
FROM Customers;

SELECT
    COUNT(*) AS TotalCustomers,

    SUM(CASE WHEN Gender IS NULL THEN 1 ELSE 0 END) AS MissingGender,

    SUM(CASE WHEN Name IS NULL THEN 1 ELSE 0 END) AS MissingName,

    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS MissingCity,

    SUM(CASE WHEN State IS NULL THEN 1 ELSE 0 END) AS MissingState,

    SUM(CASE WHEN Zip_Code IS NULL THEN 1 ELSE 0 END) AS MissingZipCode,

    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS MissingCountry,

    SUM(CASE WHEN Continent IS NULL THEN 1 ELSE 0 END) AS MissingContinent,

    SUM(CASE WHEN Birthday IS NULL THEN 1 ELSE 0 END) AS MissingBirthday

FROM Customers;

SELECT
    Country,
    COUNT(DISTINCT Continent) AS ContinentCount
FROM Customers
WHERE Country IS NOT NULL
  AND Continent IS NOT NULL
GROUP BY Country
HAVING COUNT(DISTINCT Continent) > 1;


SELECT DISTINCT
    Country,
    Continent
FROM Customers
WHERE Country IS NOT NULL
ORDER BY Country;

SELECT
    CustomerKey,
    Name,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE Country = 'Europe'
   OR TRY_CONVERT(DATE, Country) IS NOT NULL
   OR TRY_CONVERT(DATE, Continent) IS NOT NULL;

   SELECT *
FROM Customers
WHERE CustomerKey = 413393;

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    ORDINAL_POSITION
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Customers'
ORDER BY ORDINAL_POSITION;


SELECT
    COUNT(*) AS SuspiciousRecords
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL;

SELECT
    CustomerKey,
    Name,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
ORDER BY CustomerKey;


SELECT
    Country,
    COUNT(*) AS AffectedRecords
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
GROUP BY Country
ORDER BY AffectedRecords DESC;

SELECT
    Zip_Code AS PossibleCountry,
    COUNT(*) AS TotalRecords
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
GROUP BY Zip_Code
ORDER BY TotalRecords DESC;


SELECT TOP 15
    CustomerKey,
    Name,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
ORDER BY CustomerKey;


SELECT
    CustomerKey,
    Name,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
ORDER BY CustomerKey;
