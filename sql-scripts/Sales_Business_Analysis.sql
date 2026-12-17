SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Sales'
ORDER BY ORDINAL_POSITION;

SELECT
    COUNT(*) AS Total_Sales_Records,
    COUNT(DISTINCT Order_Number) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity_Sold,
    COUNT(DISTINCT CustomerKey) AS Total_Customers,
    COUNT(DISTINCT ProductKey) AS Total_Products_Sold,
    COUNT(DISTINCT StoreKey) AS Total_Stores
FROM dbo.Sales;

SELECT
    YEAR(TRY_CONVERT(date, Order_Date, 101)) AS Sales_Year,
    COUNT(DISTINCT Order_Number) AS Total_Orders,
    COUNT(*) AS Total_Records,
    SUM(Quantity) AS Total_Quantity
FROM dbo.Sales
GROUP BY YEAR(TRY_CONVERT(date, Order_Date, 101))
ORDER BY Sales_Year;

SELECT
    YEAR(TRY_CONVERT(date, Order_Date, 101)) AS Sales_Year,
    MONTH(TRY_CONVERT(date, Order_Date, 101)) AS Sales_Month,
    COUNT(DISTINCT Order_Number) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity
FROM dbo.Sales
GROUP BY
    YEAR(TRY_CONVERT(date, Order_Date, 101)),
    MONTH(TRY_CONVERT(date, Order_Date, 101))
ORDER BY Sales_Year, Sales_Month;


SELECT TOP 10
    MONTH(TRY_CONVERT(date, Order_Date, 101)) AS Sales_Month,
    COUNT(DISTINCT Order_Number) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity
FROM dbo.Sales
GROUP BY MONTH(TRY_CONVERT(date, Order_Date, 101))
ORDER BY Total_Quantity DESC;

SELECT TOP 10
    MONTH(TRY_CONVERT(date, Order_Date, 101)) AS Sales_Month,
    COUNT(DISTINCT Order_Number) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity
FROM dbo.Sales
GROUP BY MONTH(TRY_CONVERT(date, Order_Date, 101))
ORDER BY Total_Quantity DESC;

SELECT TOP 10
    CustomerKey,
    COUNT(DISTINCT Order_Number) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity
FROM dbo.Sales
GROUP BY CustomerKey
ORDER BY Total_Orders DESC;


SELECT TOP 10
    ProductKey,
    SUM(Quantity) AS Total_Quantity_Sold,
    COUNT(DISTINCT Order_Number) AS Total_Orders
FROM dbo.Sales
GROUP BY ProductKey
ORDER BY Total_Quantity_Sold DESC;


SELECT TOP 10
    StoreKey,
    COUNT(DISTINCT Order_Number) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity
FROM dbo.Sales
GROUP BY StoreKey
ORDER BY Total_Quantity DESC;

SELECT TOP 10
    st.Country,
    COUNT(DISTINCT s.Order_Number) AS Total_Orders,
    SUM(s.Quantity) AS Total_Quantity
FROM dbo.Sales s
JOIN dbo.Stores st
    ON s.StoreKey = st.StoreKey
GROUP BY st.Country
ORDER BY Total_Quantity DESC;


SELECT
    Currency_Code,
    COUNT(*) AS Total_Sales_Records,
    COUNT(DISTINCT Order_Number) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity
FROM dbo.Sales
GROUP BY Currency_Code
ORDER BY Total_Sales_Records DESC;

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Products'
ORDER BY ORDINAL_POSITION;


SELECT
    COUNT(*) AS Total_Sales_Records,
    COUNT(DISTINCT s.Order_Number) AS Total_Orders,

    SUM(s.Quantity * p.Unit_Price_USD)
        AS Total_Revenue_USD,

    SUM(s.Quantity * p.Unit_Cost_USD)
        AS Total_Cost_USD,

    SUM(
        s.Quantity * (p.Unit_Price_USD - p.Unit_Cost_USD)
    ) AS Gross_Profit_USD

FROM dbo.Sales s
LEFT JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey;

    SELECT
    SUM(s.Quantity * p.Unit_Price_USD) AS Revenue,
    SUM(s.Quantity * p.Unit_Cost_USD) AS Cost,
    SUM(s.Quantity * (p.Unit_Price_USD - p.Unit_Cost_USD)) AS Gross_Profit,
    SUM(s.Quantity * p.Unit_Price_USD)
      - SUM(s.Quantity * p.Unit_Cost_USD) AS Calculated_Profit
FROM dbo.Sales s
LEFT JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey;


    SELECT
    COUNT(*) AS Missing_Cost_Sales_Records,
    SUM(s.Quantity) AS Quantity_Sold,
    SUM(s.Quantity * p.Unit_Price_USD) AS Revenue_Without_Cost,
    COUNT(DISTINCT s.ProductKey) AS Affected_Products
FROM dbo.Sales s
INNER JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey
WHERE p.Unit_Cost_USD IS NULL;


SELECT
    SUM(s.Quantity * p.Unit_Price_USD)
        AS Revenue_With_Known_Cost,

    SUM(s.Quantity * p.Unit_Cost_USD)
        AS Total_Known_Cost,

    SUM(s.Quantity *
        (p.Unit_Price_USD - p.Unit_Cost_USD))
        AS Gross_Profit_Known_Cost,

    CAST(
        100.0 * SUM(s.Quantity *
        (p.Unit_Price_USD - p.Unit_Cost_USD))
        / NULLIF(SUM(s.Quantity * p.Unit_Price_USD), 0)
        AS DECIMAL(10,2)
    ) AS Gross_Profit_Margin_Percent

FROM dbo.Sales s
INNER JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey
WHERE p.Unit_Cost_USD IS NOT NULL;


SELECT
    YEAR(TRY_CONVERT(date, s.Order_Date, 101)) AS Sales_Year,

    SUM(s.Quantity * p.Unit_Price_USD)
        AS Total_Revenue_USD,

    SUM(s.Quantity * p.Unit_Cost_USD)
        AS Total_Cost_USD,

    SUM(s.Quantity *
        (p.Unit_Price_USD - p.Unit_Cost_USD))
        AS Gross_Profit_USD

FROM dbo.Sales s
INNER JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey

WHERE p.Unit_Cost_USD IS NOT NULL

GROUP BY YEAR(TRY_CONVERT(date, s.Order_Date, 101))
ORDER BY Sales_Year;


SELECT
    p.Category,
    SUM(s.Quantity * p.Unit_Price_USD) AS Total_Revenue_USD,
    SUM(s.Quantity * p.Unit_Cost_USD) AS Total_Cost_USD,
    SUM(s.Quantity *
        (p.Unit_Price_USD - p.Unit_Cost_USD)) AS Gross_Profit_USD,
    SUM(s.Quantity) AS Total_Quantity_Sold
FROM dbo.Sales s
INNER JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey
WHERE p.Unit_Cost_USD IS NOT NULL
GROUP BY p.Category
ORDER BY Total_Revenue_USD DESC;


SELECT TOP 10
    s.CustomerKey,
    COUNT(DISTINCT s.Order_Number) AS Total_Orders,
    SUM(s.Quantity) AS Total_Quantity,
    SUM(s.Quantity * p.Unit_Price_USD) AS Total_Revenue_USD,
    SUM(s.Quantity *
        (p.Unit_Price_USD - p.Unit_Cost_USD)) AS Gross_Profit_USD
FROM dbo.Sales s
INNER JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey
WHERE p.Unit_Cost_USD IS NOT NULL
GROUP BY s.CustomerKey
ORDER BY Total_Revenue_USD DESC;


SELECT
    st.Country,
    COUNT(DISTINCT s.Order_Number) AS Total_Orders,
    SUM(s.Quantity) AS Total_Quantity,
    SUM(s.Quantity * p.Unit_Price_USD) AS Total_Revenue_USD,
    SUM(s.Quantity *
        (p.Unit_Price_USD - p.Unit_Cost_USD)) AS Gross_Profit_USD
FROM dbo.Sales s
INNER JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey
INNER JOIN dbo.Stores st
    ON s.StoreKey = st.StoreKey
WHERE p.Unit_Cost_USD IS NOT NULL
GROUP BY st.Country
ORDER BY Total_Revenue_USD DESC;


SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Sales'
ORDER BY ORDINAL_POSITION;


SELECT
    st.StoreKey,
    st.Country,
    st.State,
    SUM(s.Quantity * p.Unit_Price_USD) AS Total_Revenue_USD,
    SUM(s.Quantity *
        (p.Unit_Price_USD - p.Unit_Cost_USD)) AS Gross_Profit_USD,
    SUM(s.Quantity) AS Total_Quantity
FROM dbo.Sales s
INNER JOIN dbo.Products p
    ON s.ProductKey = p.ProductKey
INNER JOIN dbo.Stores st
    ON s.StoreKey = st.StoreKey
WHERE p.Unit_Cost_USD IS NOT NULL
GROUP BY st.StoreKey, st.Country, st.State
ORDER BY Total_Revenue_USD DESC;
