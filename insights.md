# Key Business Insights — E-Commerce SQL Analysis
**Project 3 | DecodeLabs Batch 2026**

---

## Executive Summary

Analysis of 1,200 e-commerce orders using SQL reveals a **critical fulfillment problem**: only 19.3% of orders reach "Delivered" status, while 41.4% are cancelled or returned. Total gross revenue appears strong at $1.26M, but confirmed collected revenue is significantly lower.

---

## Finding 1 — Delivery Rate Is Dangerously Low

**Query used:** `GROUP BY OrderStatus` + `COUNT(*)`

| Status | Count | % of Total |
|---|---|---|
| Cancelled | 250 | 20.8% |
| Returned | 247 | 20.6% |
| Pending | 237 | 19.8% |
| Shipped | 235 | 19.6% |
| Delivered | 231 | **19.3%** |

**Insight:** Only 1 in 5 orders successfully reaches the customer. The business should investigate the root cause of the 41.4% cancellation + return rate before scaling marketing spend.

---

## Finding 2 — $519,673 in Lost Revenue

**Query used:** `WHERE OrderStatus IN ('Cancelled','Returned')` + `SUM(TotalPrice)`

Laptops ($83,416) and Tablets ($83,155) are the biggest sources of lost revenue. These two categories alone account for 31.9% of all unrecovered value.

**Recommendation:** Conduct a product quality review for Laptops and Tablets. Investigate whether return reasons are quality-related or expectation-related (product descriptions, imagery).

---

## Finding 3 — Instagram Is the Best Marketing Channel

**Query used:** `GROUP BY ReferralSource` + `SUM(TotalPrice)` + `HAVING SUM > 250000`

Instagram drives $275,285 in revenue from 259 orders — the highest of all 5 channels. Facebook and Google are nearly identical in revenue ($250K each) despite different order volumes.

**Recommendation:** Increase Instagram ad budget. Audit Facebook strategy — lower order volume suggests either lower reach or lower conversion.

---

## Finding 4 — Laptop Has the Best Delivery Efficiency

**Query used:** `WHERE OrderStatus = 'Delivered'` + `GROUP BY Product`

Despite not having the highest total order count, Laptops generate $40,714 in confirmed delivered revenue — the most of any product. This means Laptop buyers who complete their order are high-value customers.

**Recommendation:** Pair finding 2 and 4: focus on reducing Laptop return rates (finding 2) while also acquiring more Laptop customers (finding 4).

---

## Finding 5 — Payment Methods Are Balanced (Healthy Sign)

**Query used:** `GROUP BY PaymentMethod` + `COUNT(*)`

Order volume is nearly identical across all 5 payment methods (230–258 orders each). This is a positive signal — no over-dependence on a single payment processor.

---

## SQL Techniques Used to Generate These Insights

| Technique | Applied In |
|---|---|
| `SELECT` + `FROM` | All queries — retrieve data |
| `WHERE` | Findings 2, 3, 4 — filter by status/channel |
| `ORDER BY DESC` | All findings — rank results |
| `GROUP BY` | All findings — summarize by category |
| `COUNT(*)` | Finding 1 — measure volume |
| `SUM(TotalPrice)` | Findings 2, 3, 4 — measure revenue |
| `AVG(TotalPrice)` | Product comparison — measure order value |
| `ROUND()` | All monetary results — clean output |
| `IN (...)` | Finding 2 — filter multiple status values |
| `HAVING` | Finding 3 — filter groups by aggregate |

---

*Generated from analysis.sql | Dataset: 1,200 orders, 14 columns*
