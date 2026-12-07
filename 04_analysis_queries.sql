USE EcommerceDB;
GO

-- 1. Top 10 customers by non-cancelled spend
SELECT TOP 10
    c.CustomerID,
    c.FirstName + ' ' + c.LastName AS CustomerName,
    c.City,
    COUNT(o.OrderID) AS TotalOrders,
    SUM(o.TotalAmount) AS TotalSpent
FROM Customers AS c
INNER JOIN Orders AS o ON c.CustomerID = o.CustomerID
WHERE o.Status <> 'Cancelled'
GROUP BY c.CustomerID, c.FirstName, c.LastName, c.City
ORDER BY TotalSpent DESC;

-- 2. Sales by product category
SELECT
    p.Category,
    SUM(oi.Quantity) AS UnitsSold,
    SUM(oi.LineTotal) AS TotalSales
FROM Order_Items AS oi
INNER JOIN Products AS p ON oi.ProductID = p.ProductID
INNER JOIN Orders AS o ON oi.OrderID = o.OrderID
WHERE o.Status <> 'Cancelled'
GROUP BY p.Category
ORDER BY TotalSales DESC;

-- 3. Monthly sales trend
SELECT
    FORMAT(o.OrderDate, 'yyyy-MM') AS OrderMonth,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    SUM(o.TotalAmount) AS MonthlySales
FROM Orders AS o
WHERE o.Status <> 'Cancelled'
GROUP BY FORMAT(o.OrderDate, 'yyyy-MM')
ORDER BY OrderMonth;

-- 4. Top-selling products
SELECT TOP 10
    p.ProductID,
    p.ProductName,
    p.Category,
    SUM(oi.Quantity) AS UnitsSold,
    SUM(oi.LineTotal) AS ProductSales
FROM Order_Items AS oi
INNER JOIN Products AS p ON oi.ProductID = p.ProductID
INNER JOIN Orders AS o ON oi.OrderID = o.OrderID
WHERE o.Status <> 'Cancelled'
GROUP BY p.ProductID, p.ProductName, p.Category
ORDER BY UnitsSold DESC, ProductSales DESC;

-- 5. City performance
SELECT
    c.City,
    COUNT(DISTINCT c.CustomerID) AS TotalCustomers,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    SUM(o.TotalAmount) AS TotalSales
FROM Customers AS c
INNER JOIN Orders AS o ON c.CustomerID = o.CustomerID
WHERE o.Status <> 'Cancelled'
GROUP BY c.City
ORDER BY TotalSales DESC;

-- 6. Customers with no orders
SELECT
    c.CustomerID,
    c.FirstName + ' ' + c.LastName AS CustomerName,
    c.Email,
    c.City,
    c.SignupDate
FROM Customers AS c
LEFT JOIN Orders AS o ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL
ORDER BY c.SignupDate;

-- 7. Loyal customers: at least five non-cancelled orders
SELECT
    c.CustomerID,
    c.FirstName + ' ' + c.LastName AS CustomerName,
    COUNT(o.OrderID) AS TotalOrders,
    SUM(o.TotalAmount) AS TotalSpent,
    AVG(o.TotalAmount) AS AverageOrderValue
FROM Customers AS c
INNER JOIN Orders AS o ON c.CustomerID = o.CustomerID
WHERE o.Status <> 'Cancelled'
GROUP BY c.CustomerID, c.FirstName, c.LastName
HAVING COUNT(o.OrderID) >= 5
ORDER BY TotalSpent DESC;

-- 8. Order status summary
SELECT
    Status,
    COUNT(*) AS TotalOrders,
    SUM(TotalAmount) AS TotalOrderValue,
    AVG(TotalAmount) AS AverageOrderValue
FROM Orders
GROUP BY Status
ORDER BY TotalOrders DESC;

-- 9. Monthly revenue running total
WITH MonthlySales AS (
    SELECT FORMAT(OrderDate, 'yyyy-MM') AS OrderMonth, SUM(TotalAmount) AS MonthlyRevenue
    FROM Orders
    WHERE Status <> 'Cancelled'
    GROUP BY FORMAT(OrderDate, 'yyyy-MM')
)
SELECT
    OrderMonth,
    MonthlyRevenue,
    SUM(MonthlyRevenue) OVER (ORDER BY OrderMonth) AS RunningTotalRevenue
FROM MonthlySales
ORDER BY OrderMonth;

-- 10. Top three products within each category
WITH ProductSales AS (
    SELECT
        p.Category,
        p.ProductName,
        SUM(oi.Quantity) AS UnitsSold,
        SUM(oi.LineTotal) AS TotalSales
    FROM Order_Items AS oi
    INNER JOIN Products AS p ON oi.ProductID = p.ProductID
    INNER JOIN Orders AS o ON oi.OrderID = o.OrderID
    WHERE o.Status <> 'Cancelled'
    GROUP BY p.Category, p.ProductName
),
RankedProducts AS (
    SELECT
        Category,
        ProductName,
        UnitsSold,
        TotalSales,
        RANK() OVER (PARTITION BY Category ORDER BY TotalSales DESC) AS SalesRank
    FROM ProductSales
)
SELECT Category, ProductName, UnitsSold, TotalSales, SalesRank
FROM RankedProducts
WHERE SalesRank <= 3
ORDER BY Category, SalesRank;

-- 11. Products priced above their category average
SELECT
    p.ProductName,
    p.Category,
    p.Price,
    (SELECT AVG(p2.Price) FROM Products AS p2 WHERE p2.Category = p.Category) AS CategoryAveragePrice
FROM Products AS p
WHERE p.Price > (
    SELECT AVG(p2.Price)
    FROM Products AS p2
    WHERE p2.Category = p.Category
)
ORDER BY p.Category, p.Price DESC;

-- 12. Customer segmentation
WITH CustomerActivity AS (
    SELECT
        c.CustomerID,
        COUNT(o.OrderID) AS TotalOrders,
        COALESCE(SUM(o.TotalAmount), 0) AS TotalSpent
    FROM Customers AS c
    LEFT JOIN Orders AS o
        ON c.CustomerID = o.CustomerID
        AND o.Status <> 'Cancelled'
    GROUP BY c.CustomerID
)
SELECT
    CASE
        WHEN TotalOrders >= 5 THEN 'Loyal Customer'
        WHEN TotalOrders BETWEEN 1 AND 4 THEN 'Occasional Customer'
        ELSE 'No Purchase'
    END AS CustomerSegment,
    COUNT(*) AS CustomerCount,
    SUM(TotalSpent) AS SegmentRevenue
FROM CustomerActivity
GROUP BY
    CASE
        WHEN TotalOrders >= 5 THEN 'Loyal Customer'
        WHEN TotalOrders BETWEEN 1 AND 4 THEN 'Occasional Customer'
        ELSE 'No Purchase'
    END
ORDER BY SegmentRevenue DESC;

-- 13. Month-over-month revenue change
WITH MonthlySales AS (
    SELECT FORMAT(OrderDate, 'yyyy-MM') AS OrderMonth, SUM(TotalAmount) AS MonthlyRevenue
    FROM Orders
    WHERE Status <> 'Cancelled'
    GROUP BY FORMAT(OrderDate, 'yyyy-MM')
),
MonthlyComparison AS (
    SELECT
        OrderMonth,
        MonthlyRevenue,
        LAG(MonthlyRevenue) OVER (ORDER BY OrderMonth) AS PreviousMonthRevenue
    FROM MonthlySales
)
SELECT
    OrderMonth,
    MonthlyRevenue,
    PreviousMonthRevenue,
    MonthlyRevenue - PreviousMonthRevenue AS RevenueChange,
    CAST(
        100.0 * (MonthlyRevenue - PreviousMonthRevenue) / NULLIF(PreviousMonthRevenue, 0)
        AS DECIMAL(10,2)
    ) AS RevenueGrowthPercent
FROM MonthlyComparison
ORDER BY OrderMonth;
