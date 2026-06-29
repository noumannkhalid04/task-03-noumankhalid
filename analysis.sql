-- ============================================================
-- Project 3: SQL Data Analysis
-- DecodeLabs Industrial Training Kit | Batch 2026
-- Dataset: E-Commerce Orders (1,200 records)
-- ============================================================


-- ============================================================
-- SECTION 1: BASIC SELECT QUERIES
-- Goal: Retrieve and explore the raw dataset
-- ============================================================

-- Q1. View all columns and first 10 rows
SELECT *
FROM orders
LIMIT 10;

-- Q2. Select only business-relevant columns
SELECT OrderID, Date, CustomerID, Product, Quantity, UnitPrice, TotalPrice, OrderStatus
FROM orders
LIMIT 10;

-- Q3. Find all unique products in the dataset
SELECT DISTINCT Product
FROM orders
ORDER BY Product;

-- Q4. Find all unique order statuses
SELECT DISTINCT OrderStatus
FROM orders
ORDER BY OrderStatus;


-- ============================================================
-- SECTION 2: WHERE CLAUSE — FILTERING ROWS
-- Goal: Isolate specific subsets of data
-- ============================================================

-- Q5. All delivered orders, sorted by highest value first
SELECT OrderID, Product, TotalPrice, OrderStatus
FROM orders
WHERE OrderStatus = 'Delivered'
ORDER BY TotalPrice DESC;

-- Q6. High-value orders (TotalPrice >= $2,000)
SELECT OrderID, Product, TotalPrice, OrderStatus
FROM orders
WHERE TotalPrice >= 2000
ORDER BY TotalPrice DESC;

-- Q7. Orders placed via Instagram
SELECT OrderID, Product, TotalPrice, OrderStatus
FROM orders
WHERE ReferralSource = 'Instagram'
ORDER BY TotalPrice DESC
LIMIT 20;

-- Q8. Cancelled OR returned orders (lost revenue)
SELECT OrderID, Product, TotalPrice, OrderStatus
FROM orders
WHERE OrderStatus IN ('Cancelled', 'Returned')
ORDER BY TotalPrice DESC;

-- Q9. Laptop orders that were successfully delivered
SELECT OrderID, CustomerID, Quantity, UnitPrice, TotalPrice
FROM orders
WHERE Product = 'Laptop'
  AND OrderStatus = 'Delivered'
ORDER BY TotalPrice DESC;

-- Q10. Orders with quantity > 3 and TotalPrice > $1,000
SELECT OrderID, Product, Quantity, TotalPrice, OrderStatus
FROM orders
WHERE Quantity > 3
  AND TotalPrice > 1000
ORDER BY Quantity DESC, TotalPrice DESC;


-- ============================================================
-- SECTION 3: ORDER BY — SORTING RESULTS
-- Goal: Rank and sort data for presentation
-- ============================================================

-- Q11. All orders sorted from most expensive to cheapest
SELECT OrderID, Product, TotalPrice, OrderStatus
FROM orders
ORDER BY TotalPrice DESC;

-- Q12. Orders sorted by date (most recent first)
SELECT OrderID, Date, Product, TotalPrice, OrderStatus
FROM orders
ORDER BY Date DESC
LIMIT 20;

-- Q13. Cheapest unit price products (ascending)
SELECT OrderID, Product, UnitPrice, Quantity
FROM orders
ORDER BY UnitPrice ASC
LIMIT 10;


-- ============================================================
-- SECTION 4: GROUP BY + AGGREGATIONS (COUNT, SUM, AVG)
-- Goal: Summarize data by category for business intelligence
-- ============================================================

-- Q14. Count of orders by order status
SELECT OrderStatus,
       COUNT(*) AS OrderCount
FROM orders
GROUP BY OrderStatus
ORDER BY OrderCount DESC;

-- Q15. Total revenue and order count by product
SELECT Product,
       COUNT(*) AS OrderCount,
       ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
       ROUND(AVG(TotalPrice), 2) AS AvgOrderValue
FROM orders
GROUP BY Product
ORDER BY TotalRevenue DESC;

-- Q16. Revenue breakdown by payment method
SELECT PaymentMethod,
       COUNT(*) AS Orders,
       ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
       ROUND(AVG(TotalPrice), 2) AS AvgOrderValue
FROM orders
GROUP BY PaymentMethod
ORDER BY TotalRevenue DESC;

-- Q17. Orders and revenue by referral source (marketing ROI)
SELECT ReferralSource,
       COUNT(*) AS Orders,
       ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
       ROUND(AVG(TotalPrice), 2) AS AvgPerOrder
FROM orders
GROUP BY ReferralSource
ORDER BY TotalRevenue DESC;

-- Q18. Average quantity and unit price per product
SELECT Product,
       ROUND(AVG(Quantity), 2) AS AvgQuantity,
       ROUND(AVG(UnitPrice), 2) AS AvgUnitPrice,
       ROUND(MIN(UnitPrice), 2) AS MinUnitPrice,
       ROUND(MAX(UnitPrice), 2) AS MaxUnitPrice
FROM orders
GROUP BY Product
ORDER BY AvgUnitPrice DESC;


-- ============================================================
-- SECTION 5: COMBINING WHERE + GROUP BY
-- Goal: Filter rows first, then aggregate
-- ============================================================

-- Q19. Revenue by product — DELIVERED orders only
SELECT Product,
       COUNT(*) AS DeliveredOrders,
       ROUND(SUM(TotalPrice), 2) AS ConfirmedRevenue
FROM orders
WHERE OrderStatus = 'Delivered'
GROUP BY Product
ORDER BY ConfirmedRevenue DESC;

-- Q20. Lost revenue by product (cancelled + returned)
SELECT Product,
       COUNT(*) AS LostOrders,
       ROUND(SUM(TotalPrice), 2) AS LostRevenue
FROM orders
WHERE OrderStatus IN ('Cancelled', 'Returned')
GROUP BY Product
ORDER BY LostRevenue DESC;

-- Q21. Instagram orders — breakdown by order status
SELECT OrderStatus,
       COUNT(*) AS Orders,
       ROUND(SUM(TotalPrice), 2) AS Revenue
FROM orders
WHERE ReferralSource = 'Instagram'
GROUP BY OrderStatus
ORDER BY Orders DESC;

-- Q22. Credit card transactions for high-value orders
SELECT Product,
       COUNT(*) AS Orders,
       ROUND(SUM(TotalPrice), 2) AS TotalRevenue
FROM orders
WHERE PaymentMethod = 'Credit Card'
  AND TotalPrice >= 1000
GROUP BY Product
ORDER BY TotalRevenue DESC;


-- ============================================================
-- SECTION 6: ADVANCED — HAVING CLAUSE
-- Goal: Filter groups after aggregation (not rows before)
-- ============================================================

-- Q23. Products with more than 170 total orders
SELECT Product,
       COUNT(*) AS OrderCount
FROM orders
GROUP BY Product
HAVING COUNT(*) > 170
ORDER BY OrderCount DESC;

-- Q24. Referral sources generating over $250,000 in revenue
SELECT ReferralSource,
       ROUND(SUM(TotalPrice), 2) AS TotalRevenue
FROM orders
GROUP BY ReferralSource
HAVING SUM(TotalPrice) > 250000
ORDER BY TotalRevenue DESC;

-- Q25. Products where average order value exceeds $1,050
SELECT Product,
       ROUND(AVG(TotalPrice), 2) AS AvgOrderValue,
       COUNT(*) AS OrderCount
FROM orders
GROUP BY Product
HAVING AVG(TotalPrice) > 1050
ORDER BY AvgOrderValue DESC;


-- ============================================================
-- SECTION 7: BUSINESS INTELLIGENCE SUMMARY QUERIES
-- Goal: Executive-level insights from the dataset
-- ============================================================

-- Q26. Overall business health summary
SELECT
    COUNT(*) AS TotalOrders,
    ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
    ROUND(AVG(TotalPrice), 2) AS AvgOrderValue,
    SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END) AS DeliveredOrders,
    SUM(CASE WHEN OrderStatus IN ('Cancelled','Returned') THEN 1 ELSE 0 END) AS LostOrders,
    ROUND(
        100.0 * SUM(CASE WHEN OrderStatus = 'Delivered' THEN 1 ELSE 0 END) / COUNT(*), 1
    ) AS DeliveryRatePct
FROM orders;

-- Q27. Coupon usage analysis
SELECT
    CASE WHEN CouponCode IS NULL OR CouponCode = '' THEN 'No Coupon' ELSE CouponCode END AS CouponUsed,
    COUNT(*) AS Orders,
    ROUND(SUM(TotalPrice), 2) AS Revenue
FROM orders
GROUP BY CouponUsed
ORDER BY Orders DESC;

-- Q28. Top 10 highest individual orders
SELECT OrderID, CustomerID, Product, Quantity, TotalPrice, OrderStatus, ReferralSource
FROM orders
ORDER BY TotalPrice DESC
LIMIT 10;

-- ============================================================
-- END OF ANALYSIS
-- ============================================================
