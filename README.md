# Supply Chain Reporting Database — SQL Project

**Author:** Swathi Samikkannu  
**Tools:** SQL (SQLite) · Excel · Power BI  
**Context:** Personal portfolio project simulating a real FMCG/beauty brand supply chain reporting system  

---

## Project Overview

This project builds a fully relational supply chain database from scratch — modelling the core data flows of a multi-warehouse FMCG business across inventory management, order fulfilment, supplier performance and shipment tracking.

The database was designed to mirror the reporting workflows a Stock & Supply Chain Analyst performs daily: monitoring stock availability, flagging replenishment needs, tracking delivery performance and producing channel-level sales reports.

---

## Database Structure

| Table | Rows | Description |
|---|---|---|
| `Warehouses` | 4 | UK warehouse locations with capacity data |
| `Suppliers` | 5 | Supplier master data including lead times and reliability scores |
| `Products` | 15 | SKU-level catalogue with cost, pricing and reorder parameters |
| `Inventory` | 30 | Current stock on hand per SKU per warehouse |
| `Orders` | 20 | Customer orders across DTC, Wholesale and Retail channels |
| `Order_Lines` | 36 | Individual SKU lines within each order |
| `Shipments` | 22 | Inbound supplier deliveries and outbound customer shipments |

---

## Business Queries (10 Reports)

| # | Query Name | Business Purpose |
|---|---|---|
| 1 | Low Stock Alert | Flags SKUs below reorder level — triggers replenishment |
| 2 | Supplier Performance Scorecard | On-time rate, delay reasons, reliability by supplier |
| 3 | Top 5 Best-Selling SKUs | Revenue and unit volume by product |
| 4 | Overdue Shipments Report | Identifies late deliveries for customer service escalation |
| 5 | Inventory Value by Warehouse | Stock cost and retail value, capacity utilisation % |
| 6 | Channel Sales Performance | DTC vs Wholesale vs Retail revenue and AOV |
| 7 | Monthly Order Trend | Volume and revenue week-on-week for demand planning |
| 8 | Category Stock Coverage | Days of cover remaining per category based on sales velocity |
| 9 | Carrier Delivery Performance | On-time rate by 3PL carrier for logistics reviews |
| 10 | Full SKU Availability Dashboard | Single-view weekly stock report combining all key metrics |

---

## Key SQL Concepts Used

- `JOIN` (INNER, LEFT) across 5 related tables
- `GROUP BY` with `HAVING` for filtered aggregations
- `CASE WHEN` for conditional logic (alert levels, status flags)
- `ROUND()`, `JULIANDAY()`, `STRFTIME()` for calculations and date logic
- `NULLIF()` to avoid division-by-zero errors
- `GROUP_CONCAT()` for multi-value summarisation
- `COALESCE()` for null handling
- Subquery logic embedded in `CASE` expressions
- Window-style ranking using `ORDER BY` + `LIMIT`

---

## How to Run This Project

**Option 1 — Online (no installation needed):**  
1. Go to [sqliteonline.com](https://sqliteonline.com)  
2. Click the SQL editor area  
3. Copy and paste the full contents of `supply_chain_database.sql`  
4. Click **Run** — all tables are created, data is loaded and all 10 queries execute  

**Option 2 — Local (DB Browser for SQLite):**  
1. Download [DB Browser for SQLite](https://sqlitebrowser.org) — free  
2. Open the app → New Database → save as `supply_chain.db`  
3. Go to Execute SQL tab → paste the file contents → Run  

---

## Sample Insights from the Data

- **SKU-005 (Vitamin C Serum)** and **SKU-010 (Collagen Eye Cream)** are critically low across all warehouses — both below 50% of reorder level with 21-day supplier lead times from AsiaTrade Co., creating a stockout risk
- **ProPack Solutions (UK)** and **Coastal Brands Ltd (UK)** both achieved 100% on-time delivery — domestic suppliers significantly outperform international suppliers on reliability
- **Wholesale channel** generates the highest order revenue despite fewer orders, driven by bulk order lines
- **London Central Warehouse** holds 68% of total retail stock value — over-concentration creates a single point of failure risk for fulfilment
- **Hermes** had the lowest on-time delivery rate among carriers — flagged for 3PL performance review

---

## Skills Demonstrated

`Relational database design` · `Data modelling` · `Business reporting` · `Inventory management logic` · `Supply chain KPI analysis` · `Supplier performance monitoring` · `3PL delivery tracking` · `Demand-based stock coverage calculation`

---

## CV Bullet

> *Designed and queried a 7-table relational supply chain SQL database modelling a multi-warehouse FMCG operation — writing 10 business queries to automate low-stock alerts, supplier scorecards, overdue shipment reports and a full SKU availability dashboard, directly replicating the weekly reporting workflows of a Stock & Supply Chain Analyst role*
