-- =====================================================
-- Project: NovaMart Retail Analytics
-- Section: Data Cleaning & Data Quality Validation
-- Tool: Microsoft SQL Server
-- =====================================================


SELECT *
INTO Customers_Cleaning
FROM Customers;

SELECT COUNT(*) AS TotalRecords
FROM Customers_Cleaning;

SELECT COUNT(*) AS SuspiciousRecords
FROM Customers_Cleaning
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL;

SELECT TOP 15
    CustomerKey,
    Gender,
    Name,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
FROM Customers_Cleaning
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
ORDER BY CustomerKey;

SELECT
    COUNT(*) AS SuspiciousRecords,

    SUM(CASE WHEN Birthday IS NULL
        THEN 1 ELSE 0 END) AS MissingBirthday,

    SUM(CASE WHEN Country IN ('Europe', 'North America')
        THEN 1 ELSE 0 END) AS MisalignedCountry,

    SUM(CASE WHEN Zip_Code IN ('Germany', 'France', 'United States')
        THEN 1 ELSE 0 END) AS MisalignedZipCode

FROM Customers_Cleaning
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL;


SELECT
    CustomerKey,
    Gender,
    Name AS Combined_Name_City,
    City AS Correct_State_Code,
    State_Code AS Correct_State,
    State AS Correct_Zip_Code,
    Zip_Code AS Correct_Country,
    Country AS Correct_Continent,
    TRY_CONVERT(DATE, Continent) AS Correct_Birthday
FROM Customers_Cleaning
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
ORDER BY CustomerKey;


SELECT
    City,
    State_Code,
    COUNT(*) AS RecordCount
FROM Customers_Cleaning
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
GROUP BY City, State_Code
ORDER BY RecordCount DESC;


CREATE OR ALTER VIEW dbo.vw_Customers_Cleaned AS

SELECT
    CustomerKey,
    Gender,
    Name,

    CASE
        WHEN TRY_CONVERT(DATE, Continent) IS NOT NULL
        THEN NULL ELSE City
    END AS City,

    CASE
        WHEN TRY_CONVERT(DATE, Continent) IS NOT NULL
        THEN City ELSE State_Code
    END AS State_Code,

    CASE
        WHEN TRY_CONVERT(DATE, Continent) IS NOT NULL
        THEN State_Code ELSE State
    END AS State,

    CASE
        WHEN TRY_CONVERT(DATE, Continent) IS NOT NULL
        THEN TRY_CONVERT(VARCHAR(20), State)
        ELSE Zip_Code
    END AS Zip_Code,

    CASE
        WHEN TRY_CONVERT(DATE, Continent) IS NOT NULL
        THEN Zip_Code ELSE Country
    END AS Country,

    CASE
        WHEN TRY_CONVERT(DATE, Continent) IS NOT NULL
        THEN Country ELSE Continent
    END AS Continent,

    CASE
        WHEN TRY_CONVERT(DATE, Continent) IS NOT NULL
        THEN TRY_CONVERT(DATE, Continent)
        ELSE TRY_CONVERT(DATE, Birthday)
    END AS Birthday

FROM Customers_Cleaning;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN CustomerKey IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomerKey,

    SUM(CASE WHEN Birthday IS NULL
        THEN 1 ELSE 0 END) AS MissingBirthday,

    SUM(CASE WHEN Country IS NULL
        THEN 1 ELSE 0 END) AS MissingCountry,

    SUM(CASE WHEN Continent IS NULL
        THEN 1 ELSE 0 END) AS MissingContinent

FROM dbo.vw_Customers_Cleaned;

SELECT
    COUNT(*) AS TotalRecords,
    COUNT(DISTINCT CustomerKey) AS UniqueCustomers,
    COUNT(*) - COUNT(DISTINCT CustomerKey) AS DuplicateRecords
FROM dbo.vw_Customers_Cleaned;

SELECT
    COUNT(*) AS TotalProducts,
    COUNT(DISTINCT ProductKey) AS UniqueProducts,
    SUM(CASE WHEN ProductKey IS NULL THEN 1 ELSE 0 END) AS MissingProductKey,
    SUM(CASE WHEN Product_Name IS NULL THEN 1 ELSE 0 END) AS MissingProductName,
    SUM(CASE WHEN Brand IS NULL THEN 1 ELSE 0 END) AS MissingBrand,
    SUM(CASE WHEN Unit IS NULL THEN 1 ELSE 0 END) AS MissingUnit
FROM Products;

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Products';

SELECT
    COUNT(*) AS TotalProducts,
    COUNT(DISTINCT ProductKey) AS UniqueProducts,

    SUM(CASE WHEN ProductKey IS NULL
        THEN 1 ELSE 0 END) AS MissingProductKey,

    SUM(CASE WHEN Product_Name IS NULL
        THEN 1 ELSE 0 END) AS MissingProductName,

    SUM(CASE WHEN Brand IS NULL
        THEN 1 ELSE 0 END) AS MissingBrand,

    SUM(CASE WHEN Color IS NULL
        THEN 1 ELSE 0 END) AS MissingColor,

    SUM(CASE WHEN Unit_Cost_USD IS NULL
        THEN 1 ELSE 0 END) AS MissingUnitCost,

    SUM(CASE WHEN Unit_Price_USD IS NULL
        THEN 1 ELSE 0 END) AS MissingUnitPrice

FROM Products;

SELECT
    ProductKey,
    COUNT(*) AS DuplicateCount
FROM Products
GROUP BY ProductKey
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS TotalProducts,

    SUM(CASE WHEN Unit_Cost_USD <= 0
        THEN 1 ELSE 0 END) AS InvalidUnitCost,

    SUM(CASE WHEN Unit_Price_USD <= 0
        THEN 1 ELSE 0 END) AS InvalidUnitPrice,

    SUM(CASE WHEN Unit_Price_USD < Unit_Cost_USD
        THEN 1 ELSE 0 END) AS PriceBelowCost

FROM Products;

SELECT *
FROM Products
WHERE
    LTRIM(RTRIM(Product_Name)) = ''
    OR LTRIM(RTRIM(Brand)) = '';


    SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Stores'
ORDER BY ORDINAL_POSITION;

SELECT
    COUNT(*) AS TotalStores,
    COUNT(DISTINCT StoreKey) AS UniqueStores,

    SUM(CASE WHEN StoreKey IS NULL
        THEN 1 ELSE 0 END) AS MissingStoreKey,

    SUM(CASE WHEN Country IS NULL
        THEN 1 ELSE 0 END) AS MissingCountry,

    SUM(CASE WHEN State IS NULL
        THEN 1 ELSE 0 END) AS MissingState,

    SUM(CASE WHEN Square_Meters IS NULL
        THEN 1 ELSE 0 END) AS MissingSquareMeters,

    SUM(CASE WHEN Open_Date IS NULL
        THEN 1 ELSE 0 END) AS MissingOpenDate,

    SUM(CASE WHEN Square_Meters <= 0
        THEN 1 ELSE 0 END) AS InvalidSquareMeters

FROM Stores;



SELECT *
FROM Stores
WHERE Square_Meters IS NULL;

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Exchange_Rates'
ORDER BY ORDINAL_POSITION;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN Date IS NULL
        THEN 1 ELSE 0 END) AS MissingDate,

    SUM(CASE WHEN Currency IS NULL
        THEN 1 ELSE 0 END) AS MissingCurrency,

    SUM(CASE WHEN Exchange IS NULL
        THEN 1 ELSE 0 END) AS MissingExchange,

    SUM(CASE WHEN Exchange <= 0
        THEN 1 ELSE 0 END) AS InvalidExchange

FROM Exchange_Rates;

SELECT
    Date,
    Currency,
    COUNT(*) AS DuplicateCount
FROM Exchange_Rates
GROUP BY Date, Currency
HAVING COUNT(*) > 1;


SELECT
    MIN(Date) AS FirstDate,
    MAX(Date) AS LastDate,
    COUNT(DISTINCT Date) AS UniqueDates,
    COUNT(DISTINCT Currency) AS UniqueCurrencies
FROM Exchange_Rates;


SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Sales'
ORDER BY ORDINAL_POSITION;


SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN Order_Number IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderNumber,

    SUM(CASE WHEN Order_Date IS NULL
        THEN 1 ELSE 0 END) AS MissingOrderDate,

    SUM(CASE WHEN CustomerKey IS NULL
        THEN 1 ELSE 0 END) AS MissingCustomerKey,

    SUM(CASE WHEN StoreKey IS NULL
        THEN 1 ELSE 0 END) AS MissingStoreKey,

    SUM(CASE WHEN ProductKey IS NULL
        THEN 1 ELSE 0 END) AS MissingProductKey,

    SUM(CASE WHEN Quantity IS NULL
        THEN 1 ELSE 0 END) AS MissingQuantity,

    SUM(CASE WHEN Currency_Code IS NULL
        THEN 1 ELSE 0 END) AS MissingCurrency,

    SUM(CASE WHEN Quantity <= 0
        THEN 1 ELSE 0 END) AS InvalidQuantity

FROM Sales;



SELECT
    Order_Number,
    Line_Item,
    COUNT(*) AS DuplicateCount
FROM Sales
GROUP BY Order_Number, Line_Item
HAVING COUNT(*) > 1;


SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN Delivery_Date IS NULL
        THEN 1 ELSE 0 END) AS MissingDeliveryDate,

    SUM(CASE WHEN Delivery_Date < Order_Date
        THEN 1 ELSE 0 END) AS DeliveryBeforeOrder,

    MIN(Order_Date) AS FirstOrderDate,
    MAX(Order_Date) AS LastOrderDate

FROM Sales;


SELECT TOP 20
    Order_Number,
    Order_Date,
    Delivery_Date,
    CustomerKey,
    StoreKey,
    ProductKey,
    Quantity
FROM Sales
WHERE Delivery_Date IS NULL;

SELECT
    s.StoreKey,
    st.Country,
    st.State,
    COUNT(*) AS TotalSales,
    SUM(CASE
        WHEN s.Delivery_Date IS NULL
        THEN 1 ELSE 0
    END) AS MissingDelivery,
    SUM(CASE
        WHEN s.Delivery_Date IS NOT NULL
        THEN 1 ELSE 0
    END) AS AvailableDelivery
FROM Sales s
LEFT JOIN Stores st
    ON s.StoreKey = st.StoreKey
GROUP BY
    s.StoreKey,
    st.Country,
    st.State
ORDER BY MissingDelivery DESC;

SELECT TOP 20
    Order_Number,
    Order_Date,
    Delivery_Date,
    CustomerKey,
    StoreKey,
    ProductKey,
    Quantity
FROM Sales
WHERE Delivery_Date < Order_Date
ORDER BY Order_Date;


SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Sales'
AND COLUMN_NAME IN ('Order_Date', 'Delivery_Date');


SELECT TOP 20
    Order_Date,
    Delivery_Date,
    TRY_CONVERT(DATE, Order_Date, 101) AS OrderDate_101,
    TRY_CONVERT(DATE, Delivery_Date, 101) AS DeliveryDate_101,
    TRY_CONVERT(DATE, Order_Date, 103) AS OrderDate_103,
    TRY_CONVERT(DATE, Delivery_Date, 103) AS DeliveryDate_103
FROM Sales;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Delivery_Date IS NOT NULL
        AND TRY_CONVERT(DATE, Delivery_Date, 101) IS NOT NULL
        THEN 1 ELSE 0
    END) AS Valid_Style101,

    SUM(CASE
        WHEN Delivery_Date IS NOT NULL
        AND TRY_CONVERT(DATE, Delivery_Date, 103) IS NOT NULL
        THEN 1 ELSE 0
    END) AS Valid_Style103,

    SUM(CASE
        WHEN Delivery_Date IS NOT NULL
        AND TRY_CONVERT(DATE, Delivery_Date, 110) IS NOT NULL
        THEN 1 ELSE 0
    END) AS Valid_Style110,

    SUM(CASE
        WHEN Delivery_Date IS NOT NULL
        AND TRY_CONVERT(DATE, Delivery_Date, 105) IS NOT NULL
        THEN 1 ELSE 0
    END) AS Valid_Style105

FROM Sales;

WITH DateValidation AS
(
    SELECT
        Order_Number,
        Order_Date,
        Delivery_Date,

        TRY_CONVERT(DATE, Order_Date, 101)
            AS ConvertedOrderDate,

        TRY_CONVERT(DATE, Delivery_Date, 101)
            AS ConvertedDeliveryDate

    FROM Sales
)

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN ConvertedOrderDate IS NULL
        THEN 1 ELSE 0
    END) AS InvalidOrderDates,

    SUM(CASE
        WHEN Delivery_Date IS NOT NULL
        AND ConvertedDeliveryDate IS NULL
        THEN 1 ELSE 0
    END) AS InvalidDeliveryDates,

    SUM(CASE
        WHEN ConvertedDeliveryDate < ConvertedOrderDate
        THEN 1 ELSE 0
    END) AS DeliveryBeforeOrder,

    SUM(CASE
        WHEN ConvertedDeliveryDate IS NOT NULL
        AND ConvertedOrderDate IS NOT NULL
        THEN 1 ELSE 0
    END) AS ValidDatePairs

FROM DateValidation;

SELECT
    COUNT(*) AS TotalSales,

    SUM(CASE
        WHEN c.CustomerKey IS NULL
        THEN 1 ELSE 0
    END) AS MissingCustomerReference,

    SUM(CASE
        WHEN st.StoreKey IS NULL
        THEN 1 ELSE 0
    END) AS MissingStoreReference,

    SUM(CASE
        WHEN p.ProductKey IS NULL
        THEN 1 ELSE 0
    END) AS MissingProductReference

FROM Sales s

LEFT JOIN Customers c
    ON s.CustomerKey = c.CustomerKey

LEFT JOIN Stores st
    ON s.StoreKey = st.StoreKey

LEFT JOIN Products p
    ON s.ProductKey = p.ProductKey;

    SELECT
    COUNT(*) AS TotalSales,

    SUM(CASE
        WHEN er.Currency IS NULL
        THEN 1 ELSE 0
    END) AS MissingExchangeRateReference

FROM Sales s

LEFT JOIN Exchange_Rates er
    ON s.Currency_Code = er.Currency;


    SELECT
    COUNT(*) AS TotalSales,

    SUM(CASE
        WHEN NOT EXISTS (
            SELECT 1
            FROM Exchange_Rates er
            WHERE er.Currency = s.Currency_Code
        )
        THEN 1 ELSE 0
    END) AS MissingExchangeRateReference
FROM Sales s;

SELECT
    (SELECT COUNT(*)
     FROM Sales) AS TotalSales,

    (SELECT COUNT(*)
     FROM Sales s
     WHERE NOT EXISTS (
         SELECT 1
         FROM Exchange_Rates er
         WHERE er.Currency = s.Currency_Code
     )) AS MissingExchangeRateReference;



     SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Currency_Code IS NULL
        THEN 1 ELSE 0
    END) AS MissingCurrencyCode,

    COUNT(DISTINCT Currency_Code) AS UniqueCurrencies

FROM Sales;

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Exchange_Rates'
ORDER BY ORDINAL_POSITION;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN Date IS NULL
        THEN 1 ELSE 0
    END) AS MissingDate,

    SUM(CASE
        WHEN Currency IS NULL
        THEN 1 ELSE 0
    END) AS MissingCurrency,

    SUM(CASE
        WHEN Exchange IS NULL
        THEN 1 ELSE 0
    END) AS MissingExchange,

    SUM(CASE
        WHEN Exchange <= 0
        THEN 1 ELSE 0
    END) AS InvalidExchange,

    COUNT(DISTINCT Currency) AS UniqueCurrencies

FROM Exchange_Rates;

SELECT
    COUNT(*) AS TotalRows,
    SUM(
        CASE
            WHEN TRY_CONVERT(DATE, [Date], 101) IS NULL
            THEN 1 ELSE 0
        END
    ) AS InvalidDateFormat
FROM Exchange_Rates;

SELECT
    MIN(TRY_CONVERT(DATE, [Date], 101)) AS EarliestDate,
    MAX(TRY_CONVERT(DATE, [Date], 101)) AS LatestDate
FROM Exchange_Rates;

SELECT
    [Date],
    Currency,
    COUNT(*) AS DuplicateCount
FROM Exchange_Rates
GROUP BY
    [Date],
    Currency
HAVING COUNT(*) > 1;

SELECT
    MIN(TRY_CAST(Exchange AS FLOAT)) AS MinimumExchange,
    MAX(TRY_CAST(Exchange AS FLOAT)) AS MaximumExchange,
    AVG(TRY_CAST(Exchange AS FLOAT)) AS AverageExchange
FROM Exchange_Rates;

SELECT
    Currency,
    COUNT(*) AS TotalRecords,
    MIN(TRY_CAST(Exchange AS FLOAT)) AS MinimumExchange,
    MAX(TRY_CAST(Exchange AS FLOAT)) AS MaximumExchange,
    AVG(TRY_CAST(Exchange AS FLOAT)) AS AverageExchange
FROM Exchange_Rates
GROUP BY Currency
ORDER BY Currency;

SELECT *
FROM Data_Dictionary;

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN [Table] IS NULL OR LTRIM(RTRIM([Table])) = ''
        THEN 1 ELSE 0
    END) AS MissingTable,

    SUM(CASE
        WHEN Field IS NULL OR LTRIM(RTRIM(Field)) = ''
        THEN 1 ELSE 0
    END) AS MissingField,

    SUM(CASE
        WHEN Description IS NULL OR LTRIM(RTRIM(Description)) = ''
        THEN 1 ELSE 0
    END) AS MissingDescription

FROM Data_Dictionary;

SELECT
    [Table],
    Field,
    COUNT(*) AS DuplicateCount
FROM Data_Dictionary
GROUP BY
    [Table],
    Field
HAVING COUNT(*) > 1;

SELECT 'Sales' AS TableName, COUNT(*) AS TotalRows
FROM Sales

UNION ALL

SELECT 'Customers', COUNT(*)
FROM Customers

UNION ALL

SELECT 'Products', COUNT(*)
FROM Products

UNION ALL

SELECT 'Stores', COUNT(*)
FROM Stores

UNION ALL

SELECT 'Exchange_Rates', COUNT(*)
FROM Exchange_Rates

UNION ALL

SELECT 'Data_Dictionary', COUNT(*)
FROM Data_Dictionary;


SELECT
    ProductKey,
    Product_Name,
    Brand,
    Unit_Cost_USD,
    Unit_Price_USD
FROM Products
WHERE Unit_Cost_USD IS NULL;


SELECT
    Brand,
    Product_Name,
    Unit_Cost_USD,
    Unit_Price_USD
FROM Products
WHERE Brand IN ('Fabrikam', 'Litware')
AND Product_Name LIKE '%Refrigerator%'
ORDER BY Brand, Product_Name;

SELECT
    ProductKey,
    Product_Name,
    Brand,
    Unit_Cost_USD,
    Unit_Price_USD
FROM Products
WHERE Product_Name LIKE '%X980%'
   OR Product_Name LIKE '%L1200%'
ORDER BY Product_Name, Brand;


SELECT
    CustomerKey,
    Name,
    Birthday,
    Continent,
    Country,
    State,
    City
FROM Customers
WHERE Birthday IS NULL
   OR Continent IS NULL;

   SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Customers'
ORDER BY ORDINAL_POSITION;

SELECT TOP 10*
FROM Customers

SELECT
    COUNT(*) AS Total_Customers,

    SUM(CASE
        WHEN Birthday IS NULL THEN 1
        ELSE 0
    END) AS Missing_Birthday,

    SUM(CASE
        WHEN Continent IS NULL THEN 1
        ELSE 0
    END) AS Missing_Continent

FROM Customers;

SELECT *
FROM Customers
WHERE Continent IS NULL;


SELECT *
FROM Customers
WHERE TRY_CONVERT(DATE, Country, 101) IS NOT NULL
   OR Zip_Code = 'Europe';

   SELECT TOP 20
    CustomerKey,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE Country = 'France'
   OR State = 'France'
ORDER BY CustomerKey;

SELECT COUNT(*) AS State_France_Count
FROM Customers
WHERE State = 'France';

SELECT *
FROM Customers
WHERE State = 'France';

SELECT *
FROM Customers
WHERE TRY_CONVERT(DATE, Country) IS NOT NULL
   OR Zip_Code = 'Europe'
   OR State = 'France';

   SELECT
    COUNT(*) AS Total_Customers,
    SUM(CASE
        WHEN Birthday IS NULL THEN 1
        ELSE 0
    END) AS Missing_Birthday
FROM Customers;


SELECT TOP 20
    CustomerKey,
    Gender,
    Name,
    City,
    State,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE Birthday IS NULL
ORDER BY CustomerKey;

SELECT *
FROM Customers
WHERE CustomerKey = 670996;

SELECT
    COUNT(*) AS Total_Missing_Birthday,

    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS Missing_City,

    SUM(CASE WHEN State IS NULL THEN 1 ELSE 0 END) AS Missing_State,

    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Missing_Country,

    SUM(CASE WHEN Continent IS NULL THEN 1 ELSE 0 END) AS Missing_Continent

FROM Customers
WHERE Birthday IS NULL;

SELECT *
FROM Customers
WHERE Continent IS NULL;


SELECT
    CustomerKey,
    City,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE TRY_CONVERT(DATE, Country) IS NOT NULL;

SELECT
    CustomerKey,
    COUNT(*) AS Duplicate_Count
FROM Customers
GROUP BY CustomerKey
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS Total_Customers,
    COUNT(CustomerKey) AS Non_Null_CustomerKey,
    SUM(
        CASE
            WHEN CustomerKey IS NULL THEN 1
            ELSE 0
        END
    ) AS Missing_CustomerKey
FROM Customers;

SELECT
    Gender,
    COUNT(*) AS Customer_Count
FROM Customers
GROUP BY Gender
ORDER BY Gender;


SELECT
    COUNT(*) AS Total_Customers,
    SUM(CASE
        WHEN Gender IS NULL THEN 1
        ELSE 0
    END) AS Missing_Gender
FROM Customers;


SELECT
    COUNT(*) AS Rows_With_Extra_Spaces
FROM Customers
WHERE Gender <> LTRIM(RTRIM(Gender));

SELECT
    COUNT(*) AS Total_Customers,
    SUM(
        CASE
            WHEN Name IS NULL OR LTRIM(RTRIM(Name)) = ''
            THEN 1
            ELSE 0
        END
    ) AS Missing_or_Blank_Name
FROM Customers;

SELECT
    COUNT(*) AS Total_Customers,
    SUM(
        CASE
            WHEN City IS NULL OR LTRIM(RTRIM(City)) = ''
            THEN 1
            ELSE 0
        END
    ) AS Missing_or_Blank_City
FROM Customers;

SELECT
    COUNT(*) AS Total_Customers,
    SUM(
        CASE
            WHEN State IS NULL
              OR LTRIM(RTRIM(State)) = ''
            THEN 1
            ELSE 0
        END
    ) AS Missing_or_Blank_State
FROM Customers;

SELECT
    COUNT(*) AS Total_Customers,
    SUM(
        CASE
            WHEN State_Code IS NULL
              OR LTRIM(RTRIM(State_Code)) = ''
            THEN 1
            ELSE 0
        END
    ) AS Missing_or_Blank_State_Code
FROM Customers;

SELECT
    COUNT(*) AS Total_Customers,
    SUM(
        CASE
            WHEN Zip_Code IS NULL
              OR LTRIM(RTRIM(Zip_Code)) = ''
            THEN 1
            ELSE 0
        END
    ) AS Missing_or_Blank_Zip_Code
FROM Customers;


SELECT
    COUNT(*) AS Total_Customers,
    SUM(
        CASE
            WHEN Continent IS NULL
              OR LTRIM(RTRIM(Continent)) = ''
            THEN 1
            ELSE 0
        END
    ) AS Missing_or_Blank_Continent
FROM Customers;


SELECT
    COUNT(*) AS Total_Customers,
    SUM(
        CASE
            WHEN Birthday IS NULL
              OR LTRIM(RTRIM(Birthday)) = ''
            THEN 1
            ELSE 0
        END
    ) AS Missing_or_Blank_Birthday
FROM Customers;


SELECT COUNT(*) AS Invalid_Birthday_Count
FROM Customers
WHERE Birthday IS NOT NULL
  AND TRY_CONVERT(DATE, Birthday) IS NULL;


  SELECT COUNT(*) AS Future_Birthday_Count
FROM Customers
WHERE TRY_CONVERT(DATE, Birthday) > CAST(GETDATE() AS DATE);


SELECT
    Name,
    COUNT(*) AS Name_Count
FROM Customers
GROUP BY Name
HAVING COUNT(*) > 1
ORDER BY Name_Count DESC;

SELECT
    Gender,
    Name,
    City,
    State,
    Zip_Code,
    Country,
    Birthday,
    COUNT(*) AS Duplicate_Count
FROM Customers
GROUP BY
    Gender,
    Name,
    City,
    State,
    Zip_Code,
    Country,
    Birthday
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

SELECT
    Country,
    COUNT(DISTINCT City) AS Total_Cities,
    COUNT(*) AS Total_Customers
FROM Customers
GROUP BY Country
ORDER BY Total_Customers DESC;

SELECT
    Country,
    Continent,
    COUNT(*) AS Record_Count
FROM Customers
WHERE Country IN ('Europe', 'North America')
   OR TRY_CONVERT(DATE, Country) IS NOT NULL
GROUP BY Country, Continent
ORDER BY Country;

SELECT TOP 10
    CustomerKey,
    Name,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE Country IN ('Europe', 'North America')
ORDER BY CustomerKey;

SELECT *
FROM Customers
WHERE CustomerKey = 413393;
SELECT COUNT(*) AS Affected_Records
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
   OR TRY_CONVERT(DATE, Country) IS NOT NULL;


   SELECT
    COUNT(*) AS Total_Records,
    SUM(CASE
        WHEN Birthday IS NULL THEN 1
        ELSE 0
    END) AS Missing_Birthday,
    SUM(CASE
        WHEN TRY_CONVERT(DATE, Birthday) IS NOT NULL THEN 1
        ELSE 0
    END) AS Valid_Birthday
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL;


SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE CustomerKey = 670996;

SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE CustomerKey IN (413393, 670996);


SELECT *
INTO Customers_Backup
FROM Customers;

SELECT COUNT(*) AS Backup_Count
FROM Customers_Backup;

SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers_Backup
WHERE CustomerKey IN (413393, 670996);

SELECT
    CustomerKey,
    Country AS Country_Value,
    Continent AS Continent_Value,
    Birthday AS Birthday_Value
FROM Customers
WHERE CustomerKey IN (413393, 670996);

SELECT
    COLUMN_NAME,
    DATA_TYPE,
    ORDINAL_POSITION
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Customers'
ORDER BY ORDINAL_POSITION;
SELECT *
FROM Customers
WHERE CustomerKey = 413393;


SELECT
    COUNT(*) AS Date_In_Continent
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL;

SELECT TOP 20
    CustomerKey,
    Country AS Country_Value,
    Continent AS Continent_Value,
    Birthday AS Birthday_Value
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
ORDER BY CustomerKey;

SELECT
    DB_NAME() AS Current_Database,
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE CustomerKey = 413393;

SELECT
    Country,
    COUNT(*) AS Total_Records
FROM Customers
WHERE TRY_CONVERT(DATE, Continent) IS NOT NULL
GROUP BY Country;

SELECT
    C.CustomerKey,
    C.Country AS Current_Country,
    C.Continent AS Current_Continent,
    C.Birthday AS Current_Birthday,
    B.Country AS Backup_Country,
    B.Continent AS Backup_Continent,
    B.Birthday AS Backup_Birthday
FROM Customers C
INNER JOIN Customers_Backup B
    ON C.CustomerKey = B.CustomerKey
WHERE C.CustomerKey = 413393;

SELECT
    CustomerKey,
    CONCAT(
        '[', Country, '] | [',
        Continent, '] | [',
        COALESCE(Birthday, 'NULL'), ']'
    ) AS Column_Values
FROM Customers
WHERE CustomerKey = 413393;

SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE CustomerKey = 413393;

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Customers'
AND COLUMN_NAME IN ('Country', 'Continent', 'Birthday');

SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE Country IN (
    'Europe',
    'North America',
    'South America',
    'Asia',
    'Oceania',
    'Africa'
);


SELECT
    COUNT(*) AS Total_Customers,
    SUM(CASE
        WHEN Birthday IS NULL THEN 1
        ELSE 0
    END) AS Missing_Birthday,

    SUM(CASE
        WHEN TRY_CONVERT(date, Continent, 101) IS NOT NULL
          OR TRY_CONVERT(date, Continent, 105) IS NOT NULL
        THEN 1
        ELSE 0
    END) AS Date_Values_In_Continent

FROM Customers;


SELECT
    COUNT(*) AS Total_Matching_Records
FROM Customers
WHERE Birthday IS NULL
AND (
    TRY_CONVERT(date, Continent, 101) IS NOT NULL
    OR TRY_CONVERT(date, Continent, 105) IS NOT NULL
);


SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE Birthday IS NULL
AND TRY_CONVERT(date, Continent, 101) IS NULL
AND TRY_CONVERT(date, Continent, 105) IS NULL;

SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE Birthday IS NULL
AND (
    TRY_CONVERT(date, Country, 101) IS NOT NULL
    OR TRY_CONVERT(date, Country, 105) IS NOT NULL
    OR TRY_CONVERT(date, Continent, 101) IS NOT NULL
    OR TRY_CONVERT(date, Continent, 105) IS NOT NULL
);

SELECT *
FROM Customers
WHERE CustomerKey IN (413393, 670996);

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT CustomerKey) AS Unique_Customers
FROM Customers;

SELECT
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Customers'
ORDER BY ORDINAL_POSITION;

SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM Customers
WHERE CustomerKey = 413393;

SELECT DB_NAME() AS Current_Database;

SELECT *
FROM dbo.Customers
WHERE CustomerKey = 413393;

SELECT
    COUNT(*) AS Total_Customers,

    SUM(CASE WHEN Birthday IS NULL
        THEN 1 ELSE 0 END) AS Missing_Birthday,

    SUM(CASE WHEN Country IN (
        'Europe', 'North America', 'Asia',
        'Africa', 'South America', 'Oceania'
    ) THEN 1 ELSE 0 END) AS Invalid_Country,

    SUM(CASE WHEN TRY_CONVERT(date, Continent, 101) IS NOT NULL
        OR TRY_CONVERT(date, Continent, 105) IS NOT NULL
        THEN 1 ELSE 0 END) AS Dates_In_Continent

FROM dbo.Customers;

SELECT
    COUNT(*) AS Backup_Rows
FROM dbo.Customers_Backup;

SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM dbo.Customers_Backup
WHERE CustomerKey IN (413393, 670996);


CREATE TABLE dbo.Customers_Staging
(
    CustomerKey INT,
    Gender NVARCHAR(50),
    Name NVARCHAR(255),
    City NVARCHAR(255),
    [State Code] NVARCHAR(100),
    State NVARCHAR(255),
    [Zip Code] NVARCHAR(50),
    Country NVARCHAR(100),
    Continent NVARCHAR(100),
    Birthday NVARCHAR(50)
);
SELECT COUNT(*) AS Total_Imported_Rows
FROM dbo.Customers_Staging_Import;

SELECT TOP 10 *
FROM dbo.Customers_Staging_Import;

SELECT COUNT(*) AS Total_Imported_Rows
FROM dbo.Customers_Staging_Import;

SELECT
    (SELECT COUNT(*) FROM dbo.Customers) AS Main_Table_Rows,
    (SELECT COUNT(*) FROM dbo.Customers_Staging_Import) AS Staging_Rows;

    SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM dbo.Customers_Staging_Import
WHERE CustomerKey IN (413393, 670996);

SELECT *
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN (413393, 670996);

SELECT *
FROM dbo.Customers
WHERE Country IN ('Europe', 'North America')
   OR TRY_CONVERT(date, Continent, 101) IS NOT NULL
   OR TRY_CONVERT(date, Country, 101) IS NOT NULL;

   SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Birthday IS NULL THEN 1 ELSE 0 END) AS Missing_Birthday,
    SUM(CASE WHEN Continent IS NULL THEN 1 ELSE 0 END) AS Missing_Continent
FROM dbo.Customers_Cleaning;

SELECT
    COUNT(*) AS Affected_Records
FROM dbo.Customers_Cleaning
WHERE TRY_CONVERT(date, Continent, 101) IS NOT NULL
   OR Country IN ('Europe', 'North America');

   SELECT
    CASE
        WHEN Country IN ('Europe', 'North America')
             AND TRY_CONVERT(date, Continent, 101) IS NOT NULL
            THEN 'Pattern 1 - Birthday shifted to Continent'

        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
            THEN 'Pattern 2 - Birthday shifted to Country'

        ELSE 'Other pattern'
    END AS Issue_Type,
    COUNT(*) AS Total_Records
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
   OR TRY_CONVERT(date, Continent, 101) IS NOT NULL
   OR TRY_CONVERT(date, Country, 101) IS NOT NULL
GROUP BY
    CASE
        WHEN Country IN ('Europe', 'North America')
             AND TRY_CONVERT(date, Continent, 101) IS NOT NULL
            THEN 'Pattern 1 - Birthday shifted to Continent'
        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
            THEN 'Pattern 2 - Birthday shifted to Country'
        ELSE 'Other pattern'
    END;


    SELECT TOP 10
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM dbo.Customers_Cleaning
WHERE TRY_CONVERT(date, Continent, 101) IS NOT NULL;


SELECT TOP 10 *
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
  AND TRY_CONVERT(date, Continent, 101) IS NOT NULL;


  SELECT
    CustomerKey,
    Zip_Code AS Correct_Country,
    Country AS Correct_Continent,
    Continent AS Correct_Birthday,
    State AS Correct_Zip_Code,
    State_Code AS Correct_State
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
  AND TRY_CONVERT(date, Continent, 101) IS NOT NULL;


  BEGIN TRANSACTION;

UPDATE dbo.Customers_Cleaning
SET
    State_Code = City,

    State = CASE
        WHEN TRY_CONVERT(int, RIGHT(State, 5)) IS NOT NULL
        THEN LEFT(State, LEN(State) - 5)
        ELSE State_Code
    END,

    Zip_Code = CASE
        WHEN TRY_CONVERT(int, RIGHT(State, 5)) IS NOT NULL
        THEN RIGHT(State, 5)
        ELSE State
    END,

    Country = Zip_Code,
    Continent = Country,
    Birthday = Continent

WHERE Country IN ('Europe', 'North America')
AND TRY_CONVERT(date, Continent, 101) IS NOT NULL;

SELECT @@ROWCOUNT AS Updated_Rows;

COMMIT TRANSACTION;

SELECT
    XACT_STATE() AS Transaction_State,
    @@TRANCOUNT AS Open_Transactions;

SELECT *
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN (413393, 428901, 670996, 601901);

ROLLBACK TRANSACTION;

SELECT
    XACT_STATE() AS Transaction_State,
    @@TRANCOUNT AS Open_Transactions;


    SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Birthday IS NULL THEN 1 ELSE 0 END) AS Missing_Birthday,
    SUM(CASE WHEN Continent IS NULL THEN 1 ELSE 0 END) AS Missing_Continent
FROM dbo.Customers_Cleaning;

SELECT
    C.CustomerKey,
    C.State,
    C.Zip_Code,
    C.Country,
    C.Continent,
    C.Birthday,
    B.State AS Original_State,
    B.Zip_Code AS Original_Zip_Code,
    B.Country AS Original_Country,
    B.Continent AS Original_Continent,
    B.Birthday AS Original_Birthday
FROM dbo.Customers_Cleaning C
INNER JOIN dbo.Customers_Backup B
    ON C.CustomerKey = B.CustomerKey
WHERE C.CustomerKey IN (413393, 428901, 601901, 670996);


SELECT *
FROM dbo.Customers_Staging
WHERE CustomerKey IN (413393, 428901, 601901, 670996);

SELECT *
FROM dbo.Customers_Staging_Import
WHERE CustomerKey IN (413393, 428901, 601901, 670996);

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
FROM dbo.Customers
WHERE CustomerKey IN (413393, 428901, 601901, 670996);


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
FROM dbo.Customers_Backup
WHERE CustomerKey IN (413393, 428901, 601901, 670996);


SELECT TOP 10 *
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN (413393, 670996, 2077860);

SELECT
    CustomerKey,
    Gender,
    Name AS Name_As_Received,

    CASE
        WHEN Country IN ('Europe', 'North America')
        THEN NULL
        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
        THEN NULL
    END AS City,

    CASE
        WHEN Country IN ('Europe', 'North America')
        THEN City
        ELSE NULL
    END AS State_Code,

    CASE
        WHEN Country IN ('Europe', 'North America')
        THEN State_Code
        ELSE City
    END AS State,

    CASE
        WHEN Country IN ('Europe', 'North America')
        THEN State
        ELSE State_Code
    END AS Zip_Code,

    CASE
        WHEN Country IN ('Europe', 'North America')
        THEN Zip_Code
        ELSE State
    END AS Country,

    CASE
        WHEN Country IN ('Europe', 'North America')
        THEN Country
        ELSE Zip_Code
    END AS Continent,

    CASE
        WHEN Country IN ('Europe', 'North America')
        THEN Continent
        ELSE Country
    END AS Birthday

FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
   OR TRY_CONVERT(date, Country, 101) IS NOT NULL;

   SELECT
    CustomerKey,
    Gender,
    Name AS Name_As_Received,
    CAST(NULL AS NVARCHAR(100)) AS City,

    CASE
        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
        THEN NULL
        ELSE City
    END AS State_Code,

    CASE
        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
        THEN City
        ELSE State_Code
    END AS State,

    CASE
        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
        THEN State_Code
        ELSE State
    END AS Zip_Code,

    CASE
        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
        THEN State
        ELSE Zip_Code
    END AS Country,

    CASE
        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
        THEN Zip_Code
        ELSE Country
    END AS Continent,

    CASE
        WHEN TRY_CONVERT(date, Country, 101) IS NOT NULL
        THEN Country
        ELSE Continent
    END AS Birthday

FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
   OR TRY_CONVERT(date, Country, 101) IS NOT NULL;


   SELECT DISTINCT City
FROM dbo.Customers_Cleaning
WHERE City IS NOT NULL
  AND LTRIM(RTRIM(City)) <> ''
ORDER BY City;

SELECT
    T.CustomerKey,
    T.Name AS Merged_Name_City,
    M.Matched_City,
    CASE
        WHEN M.Matched_City IS NOT NULL
        THEN LEFT(
            T.Name,
            LEN(T.Name) - LEN(M.Matched_City)
        )
        ELSE NULL
    END AS Recovered_Name
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1 C.City AS Matched_City
    FROM dbo.Customers_Cleaning C
    WHERE C.City IS NOT NULL
      AND LEN(C.City) >= 3
      AND LEN(T.Name) > LEN(C.City)
      AND RIGHT(T.Name, LEN(C.City)) = C.City
      AND C.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(C.City) DESC
) M
WHERE T.Country IN ('Europe', 'North America')
ORDER BY T.CustomerKey;

SELECT
    T.CustomerKey,
    T.Name AS Merged_Name_City,
    M.Matched_City
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1 C.City AS Matched_City
    FROM dbo.Customers_Cleaning C
    WHERE C.City IS NOT NULL
      AND LEN(C.City) >= 3
      AND LEN(T.Name) > LEN(C.City)
      AND RIGHT(T.Name, LEN(C.City)) = C.City
      AND C.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(C.City) DESC
) M
WHERE T.Country IN ('Europe', 'North America')
  AND M.Matched_City IS NOT NULL
  AND RIGHT(T.Name, LEN(M.Matched_City) + 1) <> ' ' + M.Matched_City
ORDER BY T.CustomerKey;

SELECT
    T.CustomerKey,
    T.Name AS Merged_Name_City,
    M.Matched_City,
    LEFT(
        T.Name,
        LEN(T.Name) - LEN(M.Matched_City)
    ) AS Recovered_Name
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1 C.City AS Matched_City
    FROM dbo.Customers_Cleaning C
    WHERE C.City IS NOT NULL
      AND LEN(C.City) >= 3
      AND LEN(T.Name) > LEN(C.City)
      AND RIGHT(T.Name, LEN(C.City)) = C.City
      AND SUBSTRING(
          T.Name,
          LEN(T.Name) - LEN(C.City),
          1
      ) IN ('?', ' ')
      AND C.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(C.City) DESC
) M
WHERE T.Country IN ('Europe', 'North America')
  AND M.Matched_City IS NOT NULL
ORDER BY T.CustomerKey;



SELECT
    COUNT(*) AS Total_Matched_Records,
    COUNT(DISTINCT T.CustomerKey) AS Unique_Customers
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1 C.City AS Matched_City
    FROM dbo.Customers_Cleaning C
    WHERE C.City IS NOT NULL
      AND LEN(C.City) >= 3
      AND LEN(T.Name) > LEN(C.City)
      AND RIGHT(T.Name, LEN(C.City)) = C.City
      AND SUBSTRING(T.Name, LEN(T.Name) - LEN(C.City), 1)
          IN ('?', ' ')
      AND C.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(C.City) DESC
) M
WHERE T.Country IN ('Europe', 'North America')
  AND M.Matched_City IS NOT NULL;


  SELECT
    T.CustomerKey,
    T.Name AS Old_Name,
    M.Matched_City,
    LEFT(
        T.Name,
        LEN(T.Name) - LEN(M.Matched_City)
    ) AS Recovered_Name,
    T.City AS Old_City
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1 C.City AS Matched_City
    FROM dbo.Customers_Cleaning C
    WHERE C.City IS NOT NULL
      AND LEN(C.City) >= 3
      AND LEN(T.Name) > LEN(C.City)
      AND RIGHT(T.Name, LEN(C.City)) = C.City
      AND SUBSTRING(T.Name, LEN(T.Name) - LEN(C.City), 1)
          IN ('?', ' ')
      AND C.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(C.City) DESC
) M
WHERE T.Country IN ('Europe', 'North America')
  AND M.Matched_City IS NOT NULL
ORDER BY T.CustomerKey;





SELECT
    T.CustomerKey,
    T.Name AS Merged_Name,
    M.Matched_City,
    T.State_Code,
    M.Reference_State_Code,
    M.Reference_Country,
    CASE
        WHEN M.Reference_State_Code = T.State_Code
        THEN 'State Code Matched'
        ELSE 'Needs Review'
    END AS Validation_Status
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1
        C.City AS Matched_City,
        C.State_Code AS Reference_State_Code,
        C.Country AS Reference_Country
    FROM dbo.Customers_Cleaning C
    WHERE C.City IS NOT NULL
      AND LEN(C.City) >= 3
      AND LEN(T.Name) > LEN(C.City)
      AND RIGHT(T.Name, LEN(C.City)) = C.City
      AND SUBSTRING(T.Name, LEN(T.Name) - LEN(C.City), 1)
          IN ('?', ' ')
      AND C.State_Code = T.State_Code
      AND C.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(C.City) DESC
) M
WHERE T.Country IN ('Europe', 'North America')
  AND M.Matched_City IS NOT NULL
ORDER BY T.CustomerKey;


SELECT
    T.CustomerKey,
    T.Name AS Merged_Name,
    M.Matched_City,
    T.City AS Current_City_Value,
    M.Reference_State_Code,
    M.Reference_Country
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1
        C.City AS Matched_City,
        C.State_Code AS Reference_State_Code,
        C.Country AS Reference_Country
    FROM dbo.Customers_Cleaning C
    WHERE C.City IS NOT NULL
      AND LEN(C.City) >= 3
      AND LEN(T.Name) > LEN(C.City)
      AND RIGHT(T.Name, LEN(C.City)) = C.City
      AND SUBSTRING(T.Name, LEN(T.Name) - LEN(C.City), 1)
          IN ('?', ' ')
      AND C.State_Code = T.City
      AND C.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(C.City) DESC
) M
WHERE T.Country IN ('Europe', 'North America')
  AND M.Matched_City IS NOT NULL
ORDER BY T.CustomerKey;


BEGIN TRANSACTION;

UPDATE T
SET
    Name = LEFT(T.Name, LEN(T.Name) - LEN(M.Matched_City)),
    City = M.Matched_City,
    State_Code = T.City,
    State = T.State_Code,
    Zip_Code = T.State,
    Country = T.Zip_Code,
    Continent = T.Country,
    Birthday = T.Continent

FROM dbo.Customers_Cleaning T

CROSS APPLY
(
    SELECT TOP 1 C.City AS Matched_City
    FROM dbo.Customers_Cleaning C
    WHERE C.City IS NOT NULL
      AND LEN(C.City) >= 3
      AND LEN(T.Name) > LEN(C.City)
      AND RIGHT(T.Name, LEN(C.City)) = C.City
      AND SUBSTRING(T.Name, LEN(T.Name) - LEN(C.City), 1)
          IN ('?', ' ')
      AND C.State_Code = T.City
      AND C.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(C.City) DESC
) M

WHERE T.Country IN ('Europe', 'North America');

SELECT @@ROWCOUNT AS Updated_Records;

SELECT *
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN (521492, 601099, 1901837, 2077860);


SELECT COUNT(*) AS Remaining_Misaligned_Records
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America');


COMMIT TRANSACTION;

SELECT CustomerKey, Name, City, State_Code, State,
       Zip_Code, Country, Continent, Birthday
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
ORDER BY CustomerKey;


SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


SELECT
    COUNT(*) AS TotalCustomers,
    COUNT(City) AS NonNullCities,
    COUNT(*) - COUNT(City) AS NullCities
FROM dbo.Customers_Cleaning;



SELECT
    Country,
    COUNT(*) AS Remaining_Records
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
GROUP BY Country;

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
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
ORDER BY CustomerKey;

SELECT
    Country,
    COUNT(*) AS TotalRecords,
    SUM(CASE
        WHEN State_Code IN (
            'BY','NI','RP','RA','CA','IL','PA','TX',
            'OH','FL','NY','MI','MO','MA','CT','GA',
            'TN','NC','UT','MN','NJ','MD','CA'
        ) THEN 1 ELSE 0
    END) AS Possible_StateCode_Matches
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
GROUP BY Country;

SELECT
    Country,
    COUNT(*) AS TotalRecords,
    SUM(CASE
        WHEN City IN (
            'AK','AL','AZ','AR','CA','CO','CT','DE',
            'FL','GA','HI','ID','IL','IN','IA','KS',
            'KY','LA','MA','MD','ME','MI','MN','MO',
            'MS','MT','NC','ND','NE','NH','NJ','NM',
            'NV','NY','OH','OK','OR','PA','RI','SC',
            'SD','TN','TX','UT','VA','VT','WA','WI',
            'WV','WY'
        ) THEN 1 ELSE 0
    END) AS Possible_US_StateCodes
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
GROUP BY Country;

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
FROM dbo.Customers_Cleaning
WHERE Country = 'North America'
ORDER BY CustomerKey;

SELECT
    CustomerKey,
    Name AS Current_Name,
    City AS Current_StateCode,
    State_Code AS Current_State,
    State AS Current_ZipCode,
    Zip_Code AS Current_Country,
    Country AS Current_Continent,
    Continent AS Current_Birthday
FROM dbo.Customers_Cleaning
WHERE Country = 'North America'
ORDER BY CustomerKey;

SELECT
    T.CustomerKey,
    T.Name AS Merged_Name,
    T.City AS Current_State_Code,
    C.City AS Matched_City,
    C.State_Code AS Reference_State_Code
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1
        R.City,
        R.State_Code
    FROM dbo.Customers_Cleaning R
    WHERE R.City IS NOT NULL
      AND LEN(R.City) >= 3
      AND RIGHT(T.Name, LEN(R.City)) = R.City
      AND SUBSTRING(
          T.Name,
          LEN(T.Name) - LEN(R.City),
          1
      ) IN ('?', ' ')
      AND R.State_Code = T.City
      AND R.Country NOT IN ('Europe', 'North America')
    ORDER BY LEN(R.City) DESC
) C
WHERE T.Country = 'North America'
ORDER BY T.CustomerKey;


SELECT DISTINCT
    State_Code,
    State,
    Country,
    Continent
FROM dbo.Customers_Cleaning
WHERE State_Code IN (
    'AK','MN','MA','PA','CT','GA','MO','NC','MS',
    'MT','FL','TX','ND','NE','MI','NJ','AR','UT',
    'SC','DE'
)
ORDER BY State_Code;


SELECT DISTINCT
    State_Code,
    State
FROM dbo.Customers_Cleaning
WHERE Country = 'United States'
  AND State_Code IN (
    'AK','MN','MA','PA','CT','GA','MO','NC','MS',
    'MT','FL','TX','ND','NE','MI','NJ','AR','UT',
    'SC','DE'
  )
ORDER BY State_Code;

SELECT
    CustomerKey,
    Name,
    City AS State_Code,
    State,
    Zip_Code,
    Country,
    Continent,
    Birthday
FROM dbo.Customers_Cleaning
WHERE Country = 'North America'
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
FROM dbo.Customers_Cleaning
WHERE Country = 'North America'
ORDER BY CustomerKey;


SELECT
    CustomerKey,
    City AS Old_City,
    State_Code AS Old_State_Code,
    State AS Old_State,
    Zip_Code AS Old_Zip_Code,
    Country AS Old_Country,
    Continent AS Old_Continent,
    Birthday AS Old_Birthday
FROM dbo.Customers_Cleaning
WHERE Country = 'North America'
  AND Zip_Code = 'United States'
ORDER BY CustomerKey;

SELECT
    CustomerKey,
    City AS Current_City,
    Name AS Current_Name,
    City AS Correct_State_Code,
    State_Code AS Correct_State,
    State AS Correct_Zip_Code,
    Zip_Code AS Correct_Country,
    Country AS Correct_Continent,
    Continent AS Correct_Birthday
FROM dbo.Customers_Cleaning
WHERE Country = 'North America'
  AND Zip_Code = 'United States'
ORDER BY CustomerKey;

BEGIN TRANSACTION;

UPDATE dbo.Customers_Cleaning
SET
    State_Code = City,
    State = State_Code,
    Zip_Code = State,
    Country = Zip_Code,
    Continent = Country,
    Birthday = Continent
WHERE Country = 'North America'
  AND Zip_Code = 'United States';

DECLARE @UpdatedRows INT = @@ROWCOUNT;

SELECT @UpdatedRows AS Updated_Records;

IF @UpdatedRows = 27
BEGIN
    COMMIT TRANSACTION;
    PRINT '27 records corrected successfully.';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'Unexpected row count. Changes rolled back.';
END;

SELECT
    COUNT(*) AS Remaining_Shifted_Records
FROM dbo.Customers_Cleaning
WHERE Country = 'North America'
  AND Zip_Code = 'United States';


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
FROM dbo.Customers_Cleaning
WHERE Country = 'Europe'
ORDER BY CustomerKey;

SELECT
    Zip_Code AS Actual_Country,
    COUNT(*) AS Total_Records
FROM dbo.Customers_Cleaning
WHERE Country = 'Europe'
GROUP BY Zip_Code;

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
FROM dbo.Customers_Cleaning
WHERE Country = 'Europe'
  AND Zip_Code = 'Germany'
ORDER BY CustomerKey;

SELECT
    CustomerKey,
    Name,
    City,
    State_Code,
    State,
    Continent AS Possible_Birthday
FROM dbo.Customers_Cleaning
WHERE Country = 'Europe'
  AND Zip_Code = 'Germany'
ORDER BY CustomerKey;

SELECT
    CustomerKey,
    Name AS Current_Name,
    City AS Correct_State_Code,
    State_Code AS Correct_State,
    State AS Correct_Zip_Code,
    Zip_Code AS Correct_Country,
    Country AS Correct_Continent,
    Continent AS Correct_Birthday
FROM dbo.Customers_Cleaning
WHERE Country = 'Europe'
  AND Zip_Code = 'Germany'
ORDER BY CustomerKey;


BEGIN TRANSACTION;

UPDATE dbo.Customers_Cleaning
SET
    City = State_Code,
    State_Code = State,
    State = Zip_Code,
    Zip_Code = Country,
    Country = 'Germany',
    Continent = 'Europe',
    Birthday = Continent
WHERE Country = 'Europe'
  AND Zip_Code = 'Germany';

SELECT @@ROWCOUNT AS Updated_Records;

COMMIT TRANSACTION;

SELECT CustomerKey, City, State_Code, State,
       Zip_Code, Country, Continent, Birthday
FROM dbo.Customers_Cleaning
WHERE Country = 'Germany'
ORDER BY CustomerKey;

SELECT
    COUNT(*) AS Total_Germany_Rows,
    SUM(CASE WHEN Birthday IS NULL THEN 1 ELSE 0 END) AS Missing_Birthday,
    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS Missing_City
FROM dbo.Customers_Cleaning
WHERE Country = 'Germany';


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
FROM dbo.Customers_Cleaning
WHERE Country = 'Europe'
  AND Zip_Code = 'France'
ORDER BY CustomerKey;

SELECT
    State_Code,
    State,
    COUNT(*) AS Total_Records
FROM dbo.Customers_Cleaning
WHERE Country = 'Europe'
  AND Zip_Code = 'France'
GROUP BY State_Code, State
ORDER BY State_Code, State;


BEGIN TRANSACTION;

UPDATE dbo.Customers_Cleaning
SET
    Zip_Code = CASE
        WHEN State NOT LIKE '%[^0-9]%'
             AND LEN(State) BETWEEN 4 AND 5
        THEN State
        ELSE Zip_Code
    END,
    Country = Zip_Code,
    Continent = Country,
    Birthday = Continent
WHERE Country = 'Europe'
  AND Zip_Code = 'France';

IF @@ROWCOUNT = 23
BEGIN
    COMMIT TRANSACTION;
    PRINT '23 France records corrected.';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'Unexpected row count. Changes rolled back.';
END;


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
FROM dbo.Customers_Cleaning
WHERE Country = 'Germany'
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
FROM dbo.Customers_Cleaning
WHERE Country = 'Germany'
  AND Continent = 'Europe'
  AND Birthday IS NULL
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
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN
(413393, 428901, 430583, 442351, 445975, 566172);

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
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN
(413393, 428901, 430583, 442351, 445975, 566172);

SELECT
    T.CustomerKey,
    T.Name AS Merged_Name,
    R.City AS Possible_City,
    R.State_Code AS Possible_State_Code
FROM dbo.Customers_Cleaning T
OUTER APPLY
(
    SELECT TOP 1
        City,
        State_Code
    FROM dbo.Customers_Cleaning R
    WHERE R.Country = 'Germany'
      AND R.City IS NOT NULL
      AND LEN(R.City) >= 3
      AND RIGHT(T.Name, LEN(R.City)) = R.City
    ORDER BY LEN(R.City) DESC
) R
WHERE T.CustomerKey IN
(413393, 428901, 430583, 442351, 445975, 566172);

SELECT
    CustomerKey,
    Name,
    City,
    State_Code,
    State,
    Zip_Code
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN
(413393, 428901, 430583, 442351, 445975, 566172);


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
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN
(413393, 428901, 430583, 442351, 445975, 566172)
ORDER BY CustomerKey;

SELECT
    CustomerKey,
    City AS Current_State_Name,
    State_Code AS Current_Zip_Code,
    State AS Current_State,
    Zip_Code AS Current_Continent,
    Country,
    Continent,
    Birthday
FROM dbo.Customers_Cleaning
WHERE CustomerKey IN
(413393, 428901, 430583, 442351, 445975, 566172)
ORDER BY CustomerKey;

SELECT
    T.CustomerKey,
    T.City AS Current_State_Name,
    T.State_Code AS Current_Zip_Code,
    R.State AS Matched_State,
    R.State_Code AS Matched_State_Code,
    R.City AS Reference_City
FROM dbo.Customers_Cleaning T
LEFT JOIN dbo.Customers_Cleaning R
    ON T.State_Code = R.Zip_Code
   AND T.City = R.State
   AND R.Country = 'Germany'
WHERE T.CustomerKey IN
(413393, 428901, 430583, 442351, 445975, 566172);

SELECT
    State,
    State_Code,
    Zip_Code,
    COUNT(*) AS Reference_Count
FROM dbo.Customers_Cleaning
WHERE Country = 'Germany'
GROUP BY State, State_Code, Zip_Code
HAVING COUNT(*) > 1
ORDER BY Reference_Count DESC;

SELECT DISTINCT
    T.CustomerKey,
    T.City AS Current_State_Name,
    T.State_Code AS Current_Zip_Code,
    R.City AS Possible_City,
    R.State AS Reference_State,
    R.Zip_Code AS Reference_Zip_Code
FROM dbo.Customers_Cleaning T
LEFT JOIN dbo.Customers_Cleaning R
    ON T.State_Code = R.Zip_Code
   AND T.City = R.State
   AND R.Country = 'Germany'
WHERE T.CustomerKey IN
(413393, 428901, 430583, 442351, 445975, 566172)
ORDER BY T.CustomerKey, R.City;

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
FROM dbo.Customers_Cleaning
WHERE CustomerKey = 566172;

SELECT
    CustomerKey,
    Name,
    City,
    State_Code,
    State,
    Zip_Code,
    Country,
    Continent
FROM dbo.Customers_Cleaning
WHERE CustomerKey = 566172;

BEGIN TRANSACTION;

UPDATE dbo.Customers_Cleaning
SET
    City = 'Endichhofen',
    State_Code = 'RP',
    State = 'Rheinland-Pfalz',
    Zip_Code = '56355',
    Country = 'Germany',
    Continent = 'Europe'
WHERE CustomerKey = 566172
  AND Country = 'Germany'
  AND State_Code = '56355';

SELECT *
FROM dbo.Customers_Cleaning
WHERE CustomerKey = 566172;


commit transaction

SELECT
    CustomerKey,
    City,
    State_Code,
    State,
    Zip_Code,
    Country
FROM dbo.Customers_Cleaning
WHERE CustomerKey = 445975;

SELECT
    City,
    State,
    Zip_Code,
    COUNT(*) AS Total_Records
FROM dbo.Customers_Cleaning
WHERE Country = 'Germany'
  AND Zip_Code = '67744'
GROUP BY City, State, Zip_Code;

SELECT *
FROM dbo.Customers_Cleaning
WHERE CustomerKey = 413393;


SELECT
    City,
    State,
    Zip_Code,
    COUNT(*) AS Total_Records
FROM dbo.Customers_Cleaning
WHERE Country = 'Germany'
  AND Zip_Code = '67659'
GROUP BY City, State, Zip_Code;


SELECT
    Country,
    COUNT(*) AS Remaining_Records
FROM dbo.Customers_Cleaning
WHERE Country IN ('Europe', 'North America')
GROUP BY Country;


SELECT
    COUNT(*) AS Total_Customers,
    COUNT(DISTINCT CustomerKey) AS Unique_Customers,
    SUM(CASE WHEN Birthday IS NULL THEN 1 ELSE 0 END) AS Missing_Birthdays
FROM dbo.Customers_Cleaning;


SELECT
    CustomerKey,
    Name,
    City,
    Country,
    Continent,
    Birthday
FROM dbo.Customers_Cleaning
WHERE Birthday IS NULL;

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
FROM dbo.Customers_Cleaning
WHERE CustomerKey = 670996;


SELECT
    CustomerKey,
    Country AS Recovered_Birthday,
    State AS Recovered_Country,
    Zip_Code AS Recovered_Continent
FROM dbo.Customers_Cleaning
WHERE CustomerKey = 670996;


BEGIN TRANSACTION;

UPDATE dbo.Customers_Cleaning
SET
    Birthday = Country,
    Country = State,
    Continent = Zip_Code
WHERE CustomerKey = 670996
  AND Country = '2/13/1940'
  AND State = 'France'
  AND Zip_Code = 'Europe'
  AND Birthday IS NULL;

SELECT @@ROWCOUNT AS Updated_Records;

COMMIT TRANSACTION;


SELECT
    CustomerKey,
    Country,
    Continent,
    Birthday
FROM dbo.Customers_Cleaning
WHERE CustomerKey = 670996;



SELECT
    COUNT(*) AS Total_Customers,
    COUNT(DISTINCT CustomerKey) AS Unique_Customers,
    SUM(CASE WHEN Birthday IS NULL THEN 1 ELSE 0 END) AS Missing_Birthdays,
    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS Missing_Cities
FROM dbo.Customers_Cleaning;


SELECT
    COUNT(*) AS Total_Sales,
    COUNT(DISTINCT Order_Number) AS Unique_Orders,
    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Order_Dates,
    SUM(CASE WHEN CustomerKey IS NULL THEN 1 ELSE 0 END) AS Missing_Customer_Keys,
    SUM(CASE WHEN ProductKey IS NULL THEN 1 ELSE 0 END) AS Missing_Product_Keys,
    SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS Missing_Quantities
FROM dbo.Sales;


SELECT
    Order_Number,
    Line_Item,
    COUNT(*) AS Duplicate_Count
FROM dbo.Sales
GROUP BY Order_Number, Line_Item
HAVING COUNT(*) > 1;


SELECT COUNT(*) AS Invalid_Customer_Keys
FROM dbo.Sales S
LEFT JOIN dbo.Customers_Cleaning C
    ON S.CustomerKey = C.CustomerKey
WHERE C.CustomerKey IS NULL;

SELECT COUNT(*) AS Invalid_Product_Keys
FROM dbo.Sales S
LEFT JOIN dbo.Products P
    ON S.ProductKey = P.ProductKey
WHERE P.ProductKey IS NULL;

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Delivery_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Delivery_Dates
FROM dbo.Sales;


SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Delivery_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Delivery,
    SUM(CASE WHEN Delivery_Date IS NOT NULL THEN 1 ELSE 0 END) AS Available_Delivery
FROM dbo.Sales
WHERE Order_Date IS NOT NULL;


SELECT COUNT(*) AS Invalid_Delivery_Dates
FROM dbo.Sales
WHERE Delivery_Date < Order_Date;


SELECT TOP 20
    Order_Number,
    Line_Item,
    Order_Date,
    Delivery_Date,
    DATEDIFF(DAY, Order_Date, Delivery_Date) AS Days_Difference
FROM dbo.Sales
WHERE Delivery_Date < Order_Date
ORDER BY Order_Date;

SELECT TOP 20
    Order_Number,
    Order_Date,
    Delivery_Date
FROM dbo.Sales
WHERE TRY_CONVERT(date, Delivery_Date, 101)
    < TRY_CONVERT(date, Order_Date, 101);

    SELECT
    MIN(DATEDIFF(DAY,
        TRY_CONVERT(date, Order_Date, 101),
        TRY_CONVERT(date, Delivery_Date, 101)
    )) AS Minimum_Delivery_Days,

    MAX(DATEDIFF(DAY,
        TRY_CONVERT(date, Order_Date, 101),
        TRY_CONVERT(date, Delivery_Date, 101)
    )) AS Maximum_Delivery_Days
FROM dbo.Sales
WHERE Delivery_Date IS NOT NULL;


SELECT
    SUM(CASE WHEN Quantity <= 0 THEN 1 ELSE 0 END) AS Invalid_Quantity,
    MIN(Quantity) AS Minimum_Quantity,
    MAX(Quantity) AS Maximum_Quantity
FROM dbo.Sales;

SELECT
    COUNT(*) AS Total_Products,
    COUNT(DISTINCT ProductKey) AS Unique_Products,
    SUM(CASE WHEN Product_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Product_Names,
    SUM(CASE WHEN Brand IS NULL THEN 1 ELSE 0 END) AS Missing_Brands,
    SUM(CASE WHEN Unit_Cost_USD IS NULL THEN 1 ELSE 0 END) AS Missing_Unit_Cost,
    SUM(CASE WHEN Unit_Price_USD IS NULL THEN 1 ELSE 0 END) AS Missing_Unit_Price
FROM dbo.Products;


SELECT
    Product_Name,
    Brand,
    COUNT(*) AS Duplicate_Count
FROM dbo.Products
GROUP BY Product_Name, Brand
HAVING COUNT(*) > 1;

SELECT
    SUM(CASE WHEN Unit_Cost_USD <= 0 THEN 1 ELSE 0 END) AS Invalid_Unit_Cost,
    SUM(CASE WHEN Unit_Price_USD <= 0 THEN 1 ELSE 0 END) AS Invalid_Unit_Price,
    SUM(CASE WHEN Unit_Cost_USD > Unit_Price_USD THEN 1 ELSE 0 END) AS Cost_Greater_Than_Price
FROM dbo.Products;

SELECT
    COUNT(*) AS Total_Stores,
    COUNT(DISTINCT StoreKey) AS Unique_Stores,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Missing_Country,
    SUM(CASE WHEN State IS NULL THEN 1 ELSE 0 END) AS Missing_State,
    SUM(CASE WHEN Square_Meters IS NULL THEN 1 ELSE 0 END) AS Missing_Square_Meters,
    SUM(CASE WHEN Open_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Open_Date
FROM dbo.Stores;

SELECT *
FROM dbo.Stores
WHERE Square_Meters IS NULL;


SELECT
    Country,
    State,
    COUNT(*) AS Store_Count
FROM dbo.Stores
GROUP BY Country, State
HAVING COUNT(*) > 1;


SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT CONCAT(
        CONVERT(VARCHAR(10), [Date], 23),
        '|', Currency
    )) AS Unique_Date_Currency,
    SUM(CASE WHEN [Date] IS NULL THEN 1 ELSE 0 END) AS Missing_Dates,
    SUM(CASE WHEN Currency IS NULL THEN 1 ELSE 0 END) AS Missing_Currency,
    SUM(CASE WHEN Exchange IS NULL THEN 1 ELSE 0 END) AS Missing_Exchange
FROM dbo.Exchange_Rates;

SELECT
    SUM(CASE WHEN Exchange <= 0 THEN 1 ELSE 0 END) AS Invalid_Exchange_Rates,
    MIN(Exchange) AS Minimum_Exchange,
    MAX(Exchange) AS Maximum_Exchange
FROM dbo.Exchange_Rates;


SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Table_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Table_Name,
    SUM(CASE WHEN Field_Name IS NULL THEN 1 ELSE 0 END) AS Missing_Field_Name,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END) AS Missing_Description
FROM dbo.Data_Dictionary;

SELECT COLUMN_NAME, DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Data_Dictionary'
ORDER BY ORDINAL_POSITION;

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN [Table] IS NULL THEN 1 ELSE 0 END) AS Missing_Table,
    SUM(CASE WHEN [Field] IS NULL THEN 1 ELSE 0 END) AS Missing_Field,
    SUM(CASE WHEN [Description] IS NULL THEN 1 ELSE 0 END) AS Missing_Description
FROM dbo.Data_Dictionary;

SELECT
    [Table],
    [Field],
    COUNT(*) AS Duplicate_Count
FROM dbo.Data_Dictionary
GROUP BY [Table], [Field]
HAVING COUNT(*) > 1;






