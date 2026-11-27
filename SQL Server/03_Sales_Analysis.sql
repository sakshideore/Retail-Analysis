CREATE DATABASE Retail_Customer_Analytics;

USE Retail_Customer_Analytics;

SELECT COUNT(*) AS Total_Rows FROM Online_Retail_Cleaned;

SELECT TOP 10 *FROM Online_Retail_Cleaned;

---Total revenue
SELECT
    ROUND(SUM(TRY_CAST(Revenue AS DECIMAL(18,2))), 2) AS Total_Revenue
FROM Online_Retail_Cleaned;

---Total orders
SELECT COUNT(DISTINCT InvoiceNo) AS Total_Orders FROM Online_Retail_Cleaned;

---Total customers
SELECT COUNT(DISTINCT CustomerID) AS Total_Customers FROM Online_Retail_Cleaned;

---Revenue by country
SELECT Country,
    ROUND(SUM(TRY_CAST(Revenue AS DECIMAL(18,2))), 2) AS Total_Revenue 
FROM Online_Retail_Cleaned
GROUP BY Country
ORDER BY Total_Revenue DESC;

---Top 10 products by revenue
SELECT TOP 10 Description,
    ROUND(SUM(TRY_CAST(Quantity AS DECIMAL(18,2))), 2) AS Total_Quantity,
    ROUND(SUM(TRY_CAST(Revenue AS DECIMAL(18,2))), 2) AS Total_Revenue
FROM Online_Retail_Cleaned
GROUP BY Description
ORDER BY Total_Revenue DESC;

---Monthly revenue
SELECT
    YEAR(InvoiceDate) AS Sales_Year,
    MONTH(InvoiceDate) AS Sales_Month,
    ROUND(SUM(Revenue), 2) AS Monthly_Revenue
FROM Online_Retail_Cleaned
GROUP BY
    YEAR(InvoiceDate),
    MONTH(InvoiceDate)
ORDER BY
    Sales_Year,
    Sales_Month;

---Average order value (AOV)
WITH OrderRevenue AS
(SELECT
        InvoiceNo,
        SUM(Revenue) AS Order_Total
    FROM Online_Retail_Cleaned
    GROUP BY InvoiceNo
)
SELECT
    ROUND(AVG(Order_Total), 2) AS Average_Order_Value
FROM OrderRevenue;


---Repeat customers
WITH CustomerOrders AS
(
    SELECT
        CustomerID,
        COUNT(DISTINCT InvoiceNo) AS Order_Count
    FROM Online_Retail_Cleaned
    GROUP BY CustomerID
)
SELECT
    COUNT(*) AS Repeat_Customers
FROM CustomerOrders
WHERE Order_Count > 1;

---Revenue contribution by country (%)
SELECT
    Country,
    SUM(Revenue) AS Country_Revenue,
    ROUND(
        SUM(Revenue) * 100.0 /
        SUM(SUM(Revenue)) OVER(),
        2
    ) AS Revenue_Percentage
FROM Online_Retail_Cleaned
GROUP BY Country
ORDER BY Country_Revenue DESC;

---Rank customers by revenue
SELECT
    CustomerID,
    ROUND(SUM(Revenue), 2) AS Total_Revenue,
    DENSE_RANK() OVER (
        ORDER BY SUM(Revenue) DESC
    ) AS Customer_Rank
FROM Online_Retail_Cleaned
GROUP BY CustomerID;