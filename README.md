# Project 3: SQL Data Analysis
**DecodeLabs Industrial Training Kit | Batch 2026**

---

## Overview

This project demonstrates SQL data analysis on a real-world e-commerce dataset containing **1,200 orders** across 14 columns. The goal is to extract actionable business intelligence using core SQL techniques: `SELECT`, `WHERE`, `ORDER BY`, `GROUP BY`, and aggregate functions (`COUNT`, `SUM`, `AVG`).

---

## Dataset

| Field | Description |
|---|---|
| `OrderID` | Unique order identifier |
| `Date` | Order placement date |
| `CustomerID` | Customer identifier |
| `Product` | Product category (7 types) |
| `Quantity` | Units ordered |
| `UnitPrice` | Price per unit |
| `TotalPrice` | Total order value |
| `PaymentMethod` | Payment type (5 types) |
| `OrderStatus` | Delivered / Shipped / Pending / Cancelled / Returned |
| `ReferralSource` | Marketing channel that brought the customer |
| `CouponCode` | Discount code used (if any) |
| `ItemsInCart` | Total items in cart at checkout |

**Source file:** `Dataset_for_Data_Analytics.xlsx`  
**Table name (SQL):** `orders`

---

## File Structure

```
sql_project3/
├── README.md          ← This file (full report)
├── analysis.sql       ← All 28 SQL queries (organized by concept)
├── ecommerce.db       ← SQLite database (ready to query)
└── insights.md        ← Key business findings summary
```

---

## How to Run the Queries

**Option 1 — SQLite (recommended, no setup needed):**
```bash
sqlite3 ecommerce.db
sqlite> .read analysis.sql
```

**Option 2 — Python:**
```python
import sqlite3
import pandas as pd

conn = sqlite3.connect('ecommerce.db')
df = pd.read_sql("SELECT * FROM orders LIMIT 10", conn)
print(df)
```

**Option 3 — DB Browser for SQLite** (GUI tool, free download at sqlitebrowser.org)  
Open `ecommerce.db`, go to Execute SQL, paste any query from `analysis.sql`.

---

## SQL Concepts Demonstrated

### 1. Basic SELECT

Retrieve all records or specific columns from the dataset.

```sql
SELECT OrderID, Date, Product, Quantity, TotalPrice, OrderStatus
FROM orders
LIMIT 10;
```

**Output (first 5 rows):**

| OrderID | Date | Product | Quantity | TotalPrice | OrderStatus |
|---|---|---|---|---|---|
| ORD200000 | 2023-01-04 | Monitor | 5 | 2853.10 | Shipped |
| ORD200001 | 2024-08-23 | Phone | 2 | 302.70 | Shipped |
| ORD200002 | 2024-02-27 | Tablet | 5 | 2753.40 | Cancelled |
| ORD200003 | 2023-10-15 | Chair | 1 | 273.19 | Returned |
| ORD200004 | 2025-05-08 | Printer | 4 | 2504.04 | Delivered |

---

### 2. WHERE Clause — Filtering Rows

The `WHERE` clause acts as a row-level filter, keeping only records that match a condition.

**Filter by exact value:**
```sql
SELECT OrderID, Product, TotalPrice
FROM orders
WHERE OrderStatus = 'Delivered'
ORDER BY TotalPrice DESC;
```

**Filter by numeric threshold:**
```sql
SELECT OrderID, Product, TotalPrice, OrderStatus
FROM orders
WHERE TotalPrice >= 2000
ORDER BY TotalPrice DESC;
```

**Filter using IN (multiple values):**
```sql
SELECT OrderID, Product, TotalPrice, OrderStatus
FROM orders
WHERE OrderStatus IN ('Cancelled', 'Returned')
ORDER BY TotalPrice DESC;
```

**Combine multiple conditions with AND:**
```sql
SELECT OrderID, Product, Quantity, TotalPrice, OrderStatus
FROM orders
WHERE Product = 'Laptop'
  AND OrderStatus = 'Delivered'
ORDER BY TotalPrice DESC;
```

---

### 3. ORDER BY — Sorting Results

Sorts the final output. Can be ascending (`ASC`, default) or descending (`DESC`).

```sql
-- Most expensive orders first
SELECT OrderID, Product, TotalPrice
FROM orders
ORDER BY TotalPrice DESC;

-- Most recent orders first
SELECT OrderID, Date, Product, TotalPrice
FROM orders
ORDER BY Date DESC
LIMIT 20;
```

---

### 4. GROUP BY + Aggregate Functions

`GROUP BY` collapses rows into category buckets. Used with `COUNT()`, `SUM()`, and `AVG()` to produce summary statistics.

**Order count by status:**
```sql
SELECT OrderStatus,
       COUNT(*) AS OrderCount
FROM orders
GROUP BY OrderStatus
ORDER BY OrderCount DESC;
```

| OrderStatus | OrderCount |
|---|---|
| Cancelled | 250 |
| Returned | 247 |
| Pending | 237 |
| Shipped | 235 |
| Delivered | 231 |

**Revenue by product (COUNT + SUM + AVG):**
```sql
SELECT Product,
       COUNT(*) AS OrderCount,
       ROUND(SUM(TotalPrice), 2) AS TotalRevenue,
       ROUND(AVG(TotalPrice), 2) AS AvgOrderValue
FROM orders
GROUP BY Product
ORDER BY TotalRevenue DESC;
```

| Product | OrderCount | TotalRevenue | AvgOrderValue |
|---|---|---|---|
| Chair | 178 | $195,620.11 | $1,098.99 |
| Printer | 181 | $195,612.61 | $1,080.73 |
| Laptop | 173 | $192,126.56 | $1,110.56 |
| Tablet | 179 | $186,568.95 | $1,042.28 |
| Monitor | 163 | $175,651.41 | $1,077.62 |
| Desk | 170 | $167,459.93 | $985.06 |
| Phone | 156 | $151,722.39 | $972.58 |

---

### 5. WHERE + GROUP BY Combined

Filter rows first (with `WHERE`), then aggregate the filtered set.

**Confirmed revenue — delivered orders only:**
```sql
SELECT Product,
       COUNT(*) AS DeliveredOrders,
       ROUND(SUM(TotalPrice), 2) AS ConfirmedRevenue
FROM orders
WHERE OrderStatus = 'Delivered'
GROUP BY Product
ORDER BY ConfirmedRevenue DESC;
```

| Product | DeliveredOrders | ConfirmedRevenue |
|---|---|---|
| Laptop | 40 | $40,714.43 |
| Phone | 38 | $40,345.41 |
| Printer | 29 | $38,054.73 |
| Monitor | 31 | $35,999.62 |
| Tablet | 28 | $31,794.52 |
| Chair | 33 | $31,465.83 |
| Desk | 32 | $24,225.78 |

**Lost revenue by product (cancelled + returned):**
```sql
SELECT Product,
       COUNT(*) AS LostOrders,
       ROUND(SUM(TotalPrice), 2) AS LostRevenue
FROM orders
WHERE OrderStatus IN ('Cancelled', 'Returned')
GROUP BY Product
ORDER BY LostRevenue DESC;
```

| Product | LostOrders | LostRevenue |
|---|---|---|
| Laptop | 74 | $83,416.02 |
| Tablet | 77 | $83,155.82 |
| Monitor | 71 | $77,582.04 |
| Chair | 73 | $75,299.14 |
| Printer | 73 | $74,614.25 |
| Desk | 67 | $68,419.18 |
| Phone | 62 | $57,187.46 |

---

### 6. HAVING Clause

`HAVING` filters groups after aggregation — the equivalent of `WHERE` but for grouped results.

> Key rule: `WHERE` filters rows (before grouping). `HAVING` filters groups (after grouping).

```sql
-- Only show referral sources generating over $250,000
SELECT ReferralSource,
       ROUND(SUM(TotalPrice), 2) AS TotalRevenue
FROM orders
GROUP BY ReferralSource
HAVING SUM(TotalPrice) > 250000
ORDER BY TotalRevenue DESC;
```

| ReferralSource | TotalRevenue |
|---|---|
| Instagram | $275,285.45 |
| Email | $261,808.55 |
| Google | $250,441.48 |

```sql
-- Products where average order value exceeds $1,050
SELECT Product,
       ROUND(AVG(TotalPrice), 2) AS AvgOrderValue
FROM orders
GROUP BY Product
HAVING AVG(TotalPrice) > 1050
ORDER BY AvgOrderValue DESC;
```

| Product | AvgOrderValue |
|---|---|
| Laptop | $1,110.56 |
| Chair | $1,098.99 |
| Printer | $1,080.73 |
| Monitor | $1,077.62 |

---

## Key Business Findings

### 1. Overall Business Health

| Metric | Value |
|---|---|
| Total Orders | 1,200 |
| Total Revenue (all statuses) | $1,264,761.96 |
| Average Order Value | $1,053.97 |
| Delivered Orders | 231 (19.3%) |
| Cancelled + Returned Orders | 497 (41.4%) |

> **Critical finding:** Only 19.3% of orders are confirmed delivered. 41.4% are lost to cancellations and returns — representing approximately $519,673 in unrecovered revenue.

### 2. Top Marketing Channel

Instagram is the highest-performing acquisition channel with **259 orders** and **$275,285 in revenue**, outperforming all other channels in both volume and total value.

| Channel | Orders | Revenue |
|---|---|---|
| Instagram | 259 | $275,285.45 |
| Email | 250 | $261,808.55 |
| Google | 241 | $250,441.48 |
| Facebook | 228 | $250,410.90 |
| Referral | 222 | $226,815.58 |

### 3. Payment Method Distribution

Payments are evenly distributed across all 5 methods, with no single channel dominating — a healthy sign with no dependency risk.

| Method | Orders | Revenue |
|---|---|---|
| Credit Card | 234 | $263,847.63 |
| Online | 258 | $262,442.94 |
| Cash | 246 | $259,786.29 |
| Gift Card | 230 | $246,323.92 |
| Debit Card | 232 | $232,361.18 |

---

## SQL Execution Order (Important Concept)

SQL is written in one order but executed in a different order:

```
Written order:   SELECT → FROM → WHERE → GROUP BY → ORDER BY
Execution order: FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY
```

This means you **cannot** use a `SELECT` alias inside a `WHERE` clause, because `WHERE` runs before `SELECT`. Always use the original column name in `WHERE`.

```sql
-- WRONG: alias 'rev' does not exist at WHERE time
SELECT TotalPrice AS rev FROM orders WHERE rev > 1000;

-- CORRECT:
SELECT TotalPrice AS rev FROM orders WHERE TotalPrice > 1000;
```

---

## Tools Used

- **SQLite** — lightweight relational database (no server required)
- **Python + pandas** — data loading and preprocessing
- **DB Browser for SQLite** — optional GUI for query execution

---

*DecodeLabs Industrial Training Kit | Project 3 | Batch 2026*
