-- ============================================================
--  SUPPLY CHAIN REPORTING DATABASE
--  Author : Swathi Samikkannu
--  Tools  : SQL (SQLite compatible)
--  Purpose: Simulate a real-world FMCG/retail supply chain
--           reporting system covering inventory, orders,
--           suppliers and shipment performance.
-- ============================================================


-- ============================================================
--  SECTION 1 : SCHEMA — CREATE TABLES
-- ============================================================

-- Drop tables if they already exist (safe re-run)
DROP TABLE IF EXISTS Shipments;
DROP TABLE IF EXISTS Order_Lines;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Inventory;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Suppliers;
DROP TABLE IF EXISTS Warehouses;


-- WAREHOUSES
CREATE TABLE Warehouses (
    warehouse_id      INTEGER PRIMARY KEY,
    warehouse_name    TEXT    NOT NULL,
    location          TEXT    NOT NULL,
    capacity_units    INTEGER NOT NULL,
    manager_name      TEXT
);

-- SUPPLIERS
CREATE TABLE Suppliers (
    supplier_id       INTEGER PRIMARY KEY,
    supplier_name     TEXT    NOT NULL,
    country           TEXT    NOT NULL,
    lead_time_days    INTEGER NOT NULL,   -- average days from order to delivery
    reliability_score REAL    NOT NULL,   -- 0.0 to 1.0
    contact_email     TEXT
);

-- PRODUCTS (SKU level)
CREATE TABLE Products (
    product_id        INTEGER PRIMARY KEY,
    sku               TEXT    NOT NULL UNIQUE,
    product_name      TEXT    NOT NULL,
    category          TEXT    NOT NULL,
    unit_cost_gbp     REAL    NOT NULL,
    selling_price_gbp REAL    NOT NULL,
    reorder_level     INTEGER NOT NULL,   -- trigger replenishment below this qty
    reorder_quantity  INTEGER NOT NULL,   -- standard replenishment batch size
    supplier_id       INTEGER NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id)
);

-- INVENTORY (current stock by warehouse)
CREATE TABLE Inventory (
    inventory_id      INTEGER PRIMARY KEY,
    product_id        INTEGER NOT NULL,
    warehouse_id      INTEGER NOT NULL,
    quantity_on_hand  INTEGER NOT NULL,
    last_counted_date TEXT    NOT NULL,   -- ISO date YYYY-MM-DD
    FOREIGN KEY (product_id)  REFERENCES Products(product_id),
    FOREIGN KEY (warehouse_id) REFERENCES Warehouses(warehouse_id)
);

-- ORDERS (customer / channel orders)
CREATE TABLE Orders (
    order_id          INTEGER PRIMARY KEY,
    order_date        TEXT    NOT NULL,
    channel           TEXT    NOT NULL,   -- DTC, Wholesale, Retail
    customer_ref      TEXT,
    status            TEXT    NOT NULL,   -- Pending, Processing, Dispatched, Delivered, Cancelled
    warehouse_id      INTEGER NOT NULL,
    FOREIGN KEY (warehouse_id) REFERENCES Warehouses(warehouse_id)
);

-- ORDER LINES (each SKU within an order)
CREATE TABLE Order_Lines (
    line_id           INTEGER PRIMARY KEY,
    order_id          INTEGER NOT NULL,
    product_id        INTEGER NOT NULL,
    quantity_ordered  INTEGER NOT NULL,
    unit_price_gbp    REAL    NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- SHIPMENTS (inbound from supplier OR outbound to customer)
CREATE TABLE Shipments (
    shipment_id         INTEGER PRIMARY KEY,
    order_id            INTEGER,
    supplier_id         INTEGER,
    shipment_type       TEXT    NOT NULL,  -- Inbound, Outbound
    scheduled_date      TEXT    NOT NULL,
    actual_date         TEXT,              -- NULL if not yet delivered
    status              TEXT    NOT NULL,  -- On Time, Delayed, In Transit, Pending
    carrier             TEXT,
    tracking_ref        TEXT,
    delay_reason        TEXT,
    FOREIGN KEY (order_id)   REFERENCES Orders(order_id),
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id)
);


-- ============================================================
--  SECTION 2 : DATA — INSERT RECORDS
-- ============================================================

-- WAREHOUSES
INSERT INTO Warehouses VALUES (1, 'London Central',    'London, UK',         50000, 'James Patel');
INSERT INTO Warehouses VALUES (2, 'Manchester North',  'Manchester, UK',     35000, 'Sarah Okonkwo');
INSERT INTO Warehouses VALUES (3, 'Bristol South',     'Bristol, UK',        28000, 'Tom Hughes');
INSERT INTO Warehouses VALUES (4, 'Edinburgh Hub',     'Edinburgh, UK',      20000, 'Priya Sharma');

-- SUPPLIERS
INSERT INTO Suppliers VALUES (1, 'ProPack Solutions',     'United Kingdom', 5,  0.95, 'orders@propack.co.uk');
INSERT INTO Suppliers VALUES (2, 'EuroGoods GmbH',        'Germany',        8,  0.88, 'supply@eurogoods.de');
INSERT INTO Suppliers VALUES (3, 'AsiaTrade Co.',         'China',          21, 0.80, 'export@asiatrade.cn');
INSERT INTO Suppliers VALUES (4, 'NordicFresh AB',        'Sweden',         10, 0.92, 'logistics@nordicfresh.se');
INSERT INTO Suppliers VALUES (5, 'Coastal Brands Ltd',    'United Kingdom', 4,  0.97, 'trade@coastalbrands.co.uk');

-- PRODUCTS
INSERT INTO Products VALUES (1,  'SKU-001', 'Moisturising Face Cream 50ml',    'Skincare',    4.20,  12.99, 200, 500,  1);
INSERT INTO Products VALUES (2,  'SKU-002', 'Charcoal Facial Wash 150ml',      'Skincare',    2.80,   8.99, 150, 400,  1);
INSERT INTO Products VALUES (3,  'SKU-003', 'Beard Balm 75g',                  'Grooming',    3.50,  11.50, 100, 300,  5);
INSERT INTO Products VALUES (4,  'SKU-004', 'Classic Shaving Cream 100ml',     'Grooming',    2.10,   7.99,  80, 250,  5);
INSERT INTO Products VALUES (5,  'SKU-005', 'Vitamin C Serum 30ml',            'Skincare',    6.50,  24.99,  60, 200,  2);
INSERT INTO Products VALUES (6,  'SKU-006', 'Hair Styling Pomade 100ml',       'Hair Care',   2.90,   9.99, 120, 350,  1);
INSERT INTO Products VALUES (7,  'SKU-007', 'Scalp Treatment Shampoo 250ml',   'Hair Care',   3.20,  10.99, 180, 400,  4);
INSERT INTO Products VALUES (8,  'SKU-008', 'Exfoliating Body Scrub 200ml',    'Body Care',   3.80,  13.50,  90, 250,  3);
INSERT INTO Products VALUES (9,  'SKU-009', 'After-Shave Balm 100ml',          'Grooming',    2.60,   8.50, 100, 300,  5);
INSERT INTO Products VALUES (10, 'SKU-010', 'Collagen Eye Cream 15ml',         'Skincare',    8.20,  29.99,  40, 150,  2);
INSERT INTO Products VALUES (11, 'SKU-011', 'Natural Deodorant Stick 65g',     'Body Care',   1.90,   6.99, 200, 500,  4);
INSERT INTO Products VALUES (12, 'SKU-012', 'Lip Balm SPF15 4g',               'Skincare',    0.80,   3.50, 300, 800,  1);
INSERT INTO Products VALUES (13, 'SKU-013', 'Anti-Dandruff Conditioner 300ml', 'Hair Care',   2.50,   8.99, 150, 350,  4);
INSERT INTO Products VALUES (14, 'SKU-014', 'Sunscreen SPF50 75ml',            'Body Care',   4.50,  15.99,  70, 200,  3);
INSERT INTO Products VALUES (15, 'SKU-015', 'Nail & Cuticle Oil 10ml',         'Body Care',   1.20,   5.50, 120, 300,  5);

-- INVENTORY (quantity on hand per warehouse)
INSERT INTO Inventory VALUES (1,  1,  1, 340,  '2026-05-01');
INSERT INTO Inventory VALUES (2,  1,  2, 180,  '2026-05-01');
INSERT INTO Inventory VALUES (3,  2,  1, 210,  '2026-05-01');
INSERT INTO Inventory VALUES (4,  2,  3,  95,  '2026-05-02');
INSERT INTO Inventory VALUES (5,  3,  1, 115,  '2026-05-01');
INSERT INTO Inventory VALUES (6,  3,  2,  42,  '2026-05-02');  -- below reorder level
INSERT INTO Inventory VALUES (7,  4,  1, 130,  '2026-05-01');
INSERT INTO Inventory VALUES (8,  4,  3,  55,  '2026-05-02');
INSERT INTO Inventory VALUES (9,  5,  1,  35,  '2026-05-01');  -- below reorder level
INSERT INTO Inventory VALUES (10, 5,  2,  18,  '2026-05-03');  -- critically low
INSERT INTO Inventory VALUES (11, 6,  1, 290,  '2026-05-01');
INSERT INTO Inventory VALUES (12, 6,  4,  88,  '2026-05-02');
INSERT INTO Inventory VALUES (13, 7,  1, 420,  '2026-05-01');
INSERT INTO Inventory VALUES (14, 7,  2, 195,  '2026-05-02');
INSERT INTO Inventory VALUES (15, 8,  1, 160,  '2026-05-01');
INSERT INTO Inventory VALUES (16, 8,  3,  75,  '2026-05-02');
INSERT INTO Inventory VALUES (17, 9,  1, 220,  '2026-05-01');
INSERT INTO Inventory VALUES (18, 9,  2,  62,  '2026-05-02');
INSERT INTO Inventory VALUES (19, 10, 1,  22,  '2026-05-03');  -- below reorder level
INSERT INTO Inventory VALUES (20, 10, 4,  11,  '2026-05-03');  -- critically low
INSERT INTO Inventory VALUES (21, 11, 1, 480,  '2026-05-01');
INSERT INTO Inventory VALUES (22, 11, 3, 310,  '2026-05-02');
INSERT INTO Inventory VALUES (23, 12, 1, 650,  '2026-05-01');
INSERT INTO Inventory VALUES (24, 12, 2, 420,  '2026-05-02');
INSERT INTO Inventory VALUES (25, 13, 1, 310,  '2026-05-01');
INSERT INTO Inventory VALUES (26, 13, 3, 140,  '2026-05-02');
INSERT INTO Inventory VALUES (27, 14, 1,  45,  '2026-05-02');
INSERT INTO Inventory VALUES (28, 14, 2,  30,  '2026-05-03');  -- below reorder level
INSERT INTO Inventory VALUES (29, 15, 1, 275,  '2026-05-01');
INSERT INTO Inventory VALUES (30, 15, 4, 190,  '2026-05-02');

-- ORDERS
INSERT INTO Orders VALUES (1001, '2026-04-01', 'DTC',       'CUST-5521', 'Delivered',   1);
INSERT INTO Orders VALUES (1002, '2026-04-03', 'Wholesale',  'ACCT-0032', 'Delivered',   2);
INSERT INTO Orders VALUES (1003, '2026-04-05', 'Retail',     'ACCT-0145', 'Delivered',   1);
INSERT INTO Orders VALUES (1004, '2026-04-08', 'DTC',        'CUST-5589', 'Delivered',   3);
INSERT INTO Orders VALUES (1005, '2026-04-10', 'Wholesale',  'ACCT-0032', 'Delivered',   2);
INSERT INTO Orders VALUES (1006, '2026-04-12', 'DTC',        'CUST-5601', 'Delivered',   1);
INSERT INTO Orders VALUES (1007, '2026-04-15', 'Retail',     'ACCT-0201', 'Delivered',   4);
INSERT INTO Orders VALUES (1008, '2026-04-17', 'DTC',        'CUST-5634', 'Delivered',   1);
INSERT INTO Orders VALUES (1009, '2026-04-20', 'Wholesale',  'ACCT-0099', 'Delivered',   2);
INSERT INTO Orders VALUES (1010, '2026-04-22', 'DTC',        'CUST-5712', 'Delivered',   1);
INSERT INTO Orders VALUES (1011, '2026-04-25', 'Retail',     'ACCT-0145', 'Dispatched',  3);
INSERT INTO Orders VALUES (1012, '2026-04-28', 'DTC',        'CUST-5788', 'Dispatched',  1);
INSERT INTO Orders VALUES (1013, '2026-05-01', 'Wholesale',  'ACCT-0032', 'Processing',  2);
INSERT INTO Orders VALUES (1014, '2026-05-03', 'DTC',        'CUST-5820', 'Processing',  1);
INSERT INTO Orders VALUES (1015, '2026-05-05', 'Retail',     'ACCT-0201', 'Pending',     4);
INSERT INTO Orders VALUES (1016, '2026-05-07', 'DTC',        'CUST-5855', 'Pending',     1);
INSERT INTO Orders VALUES (1017, '2026-05-09', 'Wholesale',  'ACCT-0099', 'Pending',     2);
INSERT INTO Orders VALUES (1018, '2026-04-14', 'DTC',        'CUST-5643', 'Cancelled',   1);
INSERT INTO Orders VALUES (1019, '2026-04-18', 'Retail',     'ACCT-0301', 'Cancelled',   3);
INSERT INTO Orders VALUES (1020, '2026-05-10', 'DTC',        'CUST-5890', 'Pending',     1);

-- ORDER LINES
INSERT INTO Order_Lines VALUES (1, 1001, 1,  10, 12.99);
INSERT INTO Order_Lines VALUES (2, 1001, 3,   5, 11.50);
INSERT INTO Order_Lines VALUES (3, 1002, 7,  50, 10.99);
INSERT INTO Order_Lines VALUES (4, 1002, 11, 80,  6.99);
INSERT INTO Order_Lines VALUES (5, 1003, 2,  20,  8.99);
INSERT INTO Order_Lines VALUES (6, 1003, 4,  15,  7.99);
INSERT INTO Order_Lines VALUES (7, 1004, 5,   3, 24.99);
INSERT INTO Order_Lines VALUES (8, 1004, 10,  2, 29.99);
INSERT INTO Order_Lines VALUES (9, 1005, 1,  30, 12.99);
INSERT INTO Order_Lines VALUES (10,1005, 6,  25,  9.99);
INSERT INTO Order_Lines VALUES (11,1006, 12, 40,  3.50);
INSERT INTO Order_Lines VALUES (12,1006, 15, 20,  5.50);
INSERT INTO Order_Lines VALUES (13,1007, 8,  18, 13.50);
INSERT INTO Order_Lines VALUES (14,1007, 14,  8, 15.99);
INSERT INTO Order_Lines VALUES (15,1008, 3,  12, 11.50);
INSERT INTO Order_Lines VALUES (16,1008, 9,  10,  8.50);
INSERT INTO Order_Lines VALUES (17,1009, 7,  60, 10.99);
INSERT INTO Order_Lines VALUES (18,1009, 13, 40,  8.99);
INSERT INTO Order_Lines VALUES (19,1010, 5,   4, 24.99);
INSERT INTO Order_Lines VALUES (20,1010, 10,  3, 29.99);
INSERT INTO Order_Lines VALUES (21,1011, 2,  25,  8.99);
INSERT INTO Order_Lines VALUES (22,1011, 4,  20,  7.99);
INSERT INTO Order_Lines VALUES (23,1012, 1,   8, 12.99);
INSERT INTO Order_Lines VALUES (24,1012, 6,  15,  9.99);
INSERT INTO Order_Lines VALUES (25,1013, 11,100,  6.99);
INSERT INTO Order_Lines VALUES (26,1013, 12,150,  3.50);
INSERT INTO Order_Lines VALUES (27,1014, 5,   5, 24.99);
INSERT INTO Order_Lines VALUES (28,1014, 3,   8, 11.50);
INSERT INTO Order_Lines VALUES (29,1015, 7,  35, 10.99);
INSERT INTO Order_Lines VALUES (30,1015, 8,  22, 13.50);
INSERT INTO Order_Lines VALUES (31,1016, 1,   6, 12.99);
INSERT INTO Order_Lines VALUES (32,1016, 15, 30,  5.50);
INSERT INTO Order_Lines VALUES (33,1017, 13, 45,  8.99);
INSERT INTO Order_Lines VALUES (34,1017, 14, 12, 15.99);
INSERT INTO Order_Lines VALUES (35,1020, 5,   2, 24.99);
INSERT INTO Order_Lines VALUES (36,1020, 10,  1, 29.99);

-- SHIPMENTS (Inbound from supplier)
INSERT INTO Shipments VALUES (2001, NULL, 1, 'Inbound', '2026-04-05', '2026-04-05', 'On Time',  'Royal Mail',  'RM-44821', NULL);
INSERT INTO Shipments VALUES (2002, NULL, 2, 'Inbound', '2026-04-10', '2026-04-12', 'Delayed',  'DHL Express', 'DHL-98132','Port congestion');
INSERT INTO Shipments VALUES (2003, NULL, 3, 'Inbound', '2026-04-15', '2026-04-22', 'Delayed',  'FedEx',       'FX-55901', 'Customs clearance hold');
INSERT INTO Shipments VALUES (2004, NULL, 4, 'Inbound', '2026-04-18', '2026-04-18', 'On Time',  'DHL Express', 'DHL-98200', NULL);
INSERT INTO Shipments VALUES (2005, NULL, 5, 'Inbound', '2026-04-22', '2026-04-22', 'On Time',  'Royal Mail',  'RM-44899', NULL);
INSERT INTO Shipments VALUES (2006, NULL, 1, 'Inbound', '2026-05-02', '2026-05-02', 'On Time',  'Royal Mail',  'RM-45010', NULL);
INSERT INTO Shipments VALUES (2007, NULL, 2, 'Inbound', '2026-05-08', NULL,         'In Transit','DHL Express','DHL-98401', NULL);
INSERT INTO Shipments VALUES (2008, NULL, 3, 'Inbound', '2026-05-20', NULL,         'Pending',   'FedEx',      NULL,        NULL);

-- SHIPMENTS (Outbound to customer)
INSERT INTO Shipments VALUES (3001,1001,NULL,'Outbound','2026-04-02','2026-04-03','On Time', 'DPD',        'DPD-10021', NULL);
INSERT INTO Shipments VALUES (3002,1002,NULL,'Outbound','2026-04-05','2026-04-05','On Time', 'Hermes',     'HRM-20045', NULL);
INSERT INTO Shipments VALUES (3003,1003,NULL,'Outbound','2026-04-07','2026-04-08','On Time', 'Royal Mail', 'RM-44830',  NULL);
INSERT INTO Shipments VALUES (3004,1004,NULL,'Outbound','2026-04-09','2026-04-10','On Time', 'DPD',        'DPD-10045', NULL);
INSERT INTO Shipments VALUES (3005,1005,NULL,'Outbound','2026-04-12','2026-04-12','On Time', 'Hermes',     'HRM-20088', NULL);
INSERT INTO Shipments VALUES (3006,1006,NULL,'Outbound','2026-04-13','2026-04-15','Delayed', 'DPD',        'DPD-10061','Driver shortage');
INSERT INTO Shipments VALUES (3007,1007,NULL,'Outbound','2026-04-16','2026-04-17','On Time', 'Royal Mail', 'RM-44867',  NULL);
INSERT INTO Shipments VALUES (3008,1008,NULL,'Outbound','2026-04-18','2026-04-21','Delayed', 'Hermes',     'HRM-20120','Sorting centre delay');
INSERT INTO Shipments VALUES (3009,1009,NULL,'Outbound','2026-04-21','2026-04-22','On Time', 'DPD',        'DPD-10090', NULL);
INSERT INTO Shipments VALUES (3010,1010,NULL,'Outbound','2026-04-23','2026-04-24','On Time', 'Hermes',     'HRM-20145', NULL);
INSERT INTO Shipments VALUES (3011,1011,NULL,'Outbound','2026-04-27',NULL,        'In Transit','DPD',      'DPD-10110', NULL);
INSERT INTO Shipments VALUES (3012,1012,NULL,'Outbound','2026-04-30',NULL,        'In Transit','Royal Mail','RM-44910',  NULL);
INSERT INTO Shipments VALUES (3013,1013,NULL,'Outbound','2026-05-04',NULL,        'In Transit','Hermes',   'HRM-20190', NULL);
INSERT INTO Shipments VALUES (3014,1014,NULL,'Outbound','2026-05-06',NULL,        'In Transit','DPD',      'DPD-10131', NULL);


-- ============================================================
--  SECTION 3 : BUSINESS QUERIES
-- ============================================================


-- ── QUERY 1 ─────────────────────────────────────────────────
-- Low Stock Alert
-- Products where total stock across ALL warehouses
-- is below the reorder level. Triggers replenishment.
-- ── ─────────────────────────────────────────────────────────
SELECT
    p.sku,
    p.product_name,
    p.category,
    SUM(i.quantity_on_hand)  AS total_stock,
    p.reorder_level,
    p.reorder_quantity,
    s.supplier_name,
    s.lead_time_days,
    CASE
        WHEN SUM(i.quantity_on_hand) = 0          THEN 'OUT OF STOCK'
        WHEN SUM(i.quantity_on_hand) < p.reorder_level * 0.5 THEN 'CRITICAL'
        ELSE 'LOW'
    END AS alert_level
FROM Products p
JOIN Inventory i ON p.product_id = i.product_id
JOIN Suppliers s ON p.supplier_id = s.supplier_id
GROUP BY p.product_id
HAVING total_stock < p.reorder_level
ORDER BY total_stock ASC;


-- ── QUERY 2 ─────────────────────────────────────────────────
-- Supplier Performance Scorecard
-- Ranks suppliers by on-time delivery rate,
-- average delay (days) and reliability score.
-- ── ─────────────────────────────────────────────────────────
SELECT
    s.supplier_name,
    s.country,
    s.lead_time_days                                   AS promised_lead_days,
    COUNT(sh.shipment_id)                              AS total_shipments,
    SUM(CASE WHEN sh.status = 'On Time' THEN 1 ELSE 0 END) AS on_time_count,
    ROUND(
        SUM(CASE WHEN sh.status = 'On Time' THEN 1 ELSE 0 END) * 100.0
        / COUNT(sh.shipment_id), 1
    )                                                  AS on_time_pct,
    s.reliability_score * 100                          AS reliability_score_pct,
    GROUP_CONCAT(DISTINCT sh.delay_reason)             AS delay_reasons
FROM Suppliers s
LEFT JOIN Shipments sh ON s.supplier_id = sh.supplier_id
    AND sh.shipment_type = 'Inbound'
    AND sh.actual_date IS NOT NULL
GROUP BY s.supplier_id
ORDER BY on_time_pct DESC;


-- ── QUERY 3 ─────────────────────────────────────────────────
-- Top 5 Best-Selling SKUs by Revenue
-- Identifies highest-value products to prioritise
-- for stock availability and replenishment.
-- ── ─────────────────────────────────────────────────────────
SELECT
    p.sku,
    p.product_name,
    p.category,
    SUM(ol.quantity_ordered)                           AS total_units_sold,
    ROUND(SUM(ol.quantity_ordered * ol.unit_price_gbp), 2) AS total_revenue_gbp,
    ROUND(AVG(ol.unit_price_gbp), 2)                   AS avg_selling_price,
    COUNT(DISTINCT ol.order_id)                        AS number_of_orders
FROM Order_Lines ol
JOIN Products p ON ol.product_id = p.product_id
JOIN Orders o   ON ol.order_id   = o.order_id
WHERE o.status NOT IN ('Cancelled')
GROUP BY p.product_id
ORDER BY total_revenue_gbp DESC
LIMIT 5;


-- ── QUERY 4 ─────────────────────────────────────────────────
-- Overdue Shipments Report
-- Flags any outbound orders where scheduled delivery
-- has passed but status is still not Delivered.
-- ── ─────────────────────────────────────────────────────────
SELECT
    sh.shipment_id,
    o.order_id,
    o.channel,
    o.customer_ref,
    sh.scheduled_date,
    sh.actual_date,
    sh.status,
    sh.carrier,
    sh.tracking_ref,
    CASE
        WHEN sh.actual_date IS NULL
         AND sh.scheduled_date < DATE('now') THEN 'OVERDUE'
        WHEN sh.actual_date > sh.scheduled_date THEN 'DELIVERED LATE'
        ELSE 'ON SCHEDULE'
    END AS delivery_flag,
    COALESCE(
        CAST(JULIANDAY(sh.actual_date) - JULIANDAY(sh.scheduled_date) AS INTEGER),
        CAST(JULIANDAY(DATE('now'))    - JULIANDAY(sh.scheduled_date) AS INTEGER)
    ) AS days_variance
FROM Shipments sh
JOIN Orders o ON sh.order_id = o.order_id
WHERE sh.shipment_type = 'Outbound'
  AND o.status NOT IN ('Cancelled', 'Delivered')
ORDER BY sh.scheduled_date ASC;


-- ── QUERY 5 ─────────────────────────────────────────────────
-- Total Inventory Value by Warehouse
-- Used for financial stock reporting and
-- warehouse utilisation planning.
-- ── ─────────────────────────────────────────────────────────
SELECT
    w.warehouse_name,
    w.location,
    COUNT(DISTINCT i.product_id)                       AS distinct_skus,
    SUM(i.quantity_on_hand)                            AS total_units,
    ROUND(SUM(i.quantity_on_hand * p.unit_cost_gbp), 2) AS stock_cost_value_gbp,
    ROUND(SUM(i.quantity_on_hand * p.selling_price_gbp), 2) AS stock_retail_value_gbp,
    ROUND(
        SUM(i.quantity_on_hand) * 100.0 / w.capacity_units, 1
    )                                                  AS capacity_used_pct
FROM Inventory i
JOIN Products   p ON i.product_id   = p.product_id
JOIN Warehouses w ON i.warehouse_id = w.warehouse_id
GROUP BY w.warehouse_id
ORDER BY stock_retail_value_gbp DESC;


-- ── QUERY 6 ─────────────────────────────────────────────────
-- Channel Sales Performance
-- Compares DTC vs Wholesale vs Retail by
-- order volume, revenue and average order value.
-- ── ─────────────────────────────────────────────────────────
SELECT
    o.channel,
    COUNT(DISTINCT o.order_id)                         AS total_orders,
    SUM(ol.quantity_ordered)                           AS total_units_sold,
    ROUND(SUM(ol.quantity_ordered * ol.unit_price_gbp), 2) AS total_revenue_gbp,
    ROUND(
        SUM(ol.quantity_ordered * ol.unit_price_gbp)
        / COUNT(DISTINCT o.order_id), 2
    )                                                  AS avg_order_value_gbp
FROM Orders o
JOIN Order_Lines ol ON o.order_id = ol.order_id
WHERE o.status NOT IN ('Cancelled')
GROUP BY o.channel
ORDER BY total_revenue_gbp DESC;


-- ── QUERY 7 ─────────────────────────────────────────────────
-- Monthly Order Trend (April–May 2026)
-- Tracks order volume and revenue week by week
-- to surface demand patterns for forecasting.
-- ── ─────────────────────────────────────────────────────────
SELECT
    STRFTIME('%Y-%m', o.order_date)                    AS month,
    COUNT(DISTINCT o.order_id)                         AS orders_placed,
    SUM(ol.quantity_ordered)                           AS units_ordered,
    ROUND(SUM(ol.quantity_ordered * ol.unit_price_gbp), 2) AS revenue_gbp,
    COUNT(CASE WHEN o.status = 'Cancelled' THEN 1 END) AS cancellations
FROM Orders o
JOIN Order_Lines ol ON o.order_id = ol.order_id
GROUP BY month
ORDER BY month ASC;


-- ── QUERY 8 ─────────────────────────────────────────────────
-- Category-Level Stock Coverage Report
-- How many days of stock remain per category
-- based on recent sales velocity.
-- ── ─────────────────────────────────────────────────────────
SELECT
    p.category,
    SUM(i.quantity_on_hand)                            AS current_stock,
    SUM(ol.quantity_ordered)                           AS units_sold_last_40_days,
    ROUND(SUM(ol.quantity_ordered) / 40.0, 1)          AS avg_daily_demand,
    ROUND(
        SUM(i.quantity_on_hand)
        / NULLIF(SUM(ol.quantity_ordered) / 40.0, 0)
    , 0)                                               AS days_cover_remaining,
    CASE
        WHEN SUM(i.quantity_on_hand)
           / NULLIF(SUM(ol.quantity_ordered) / 40.0, 0) < 14 THEN 'REORDER NOW'
        WHEN SUM(i.quantity_on_hand)
           / NULLIF(SUM(ol.quantity_ordered) / 40.0, 0) < 30 THEN 'MONITOR'
        ELSE 'HEALTHY'
    END AS stock_status
FROM Products p
JOIN Inventory   i  ON p.product_id = i.product_id
JOIN Order_Lines ol ON p.product_id = ol.product_id
JOIN Orders      o  ON ol.order_id  = o.order_id
WHERE o.status NOT IN ('Cancelled')
  AND o.order_date >= DATE('now', '-40 days')
GROUP BY p.category
ORDER BY days_cover_remaining ASC;


-- ── QUERY 9 ─────────────────────────────────────────────────
-- Outbound Delivery Performance Summary
-- Calculates on-time delivery rate by carrier —
-- supports 3PL performance reviews.
-- ── ─────────────────────────────────────────────────────────
SELECT
    sh.carrier,
    COUNT(sh.shipment_id)                              AS total_deliveries,
    SUM(CASE WHEN sh.status = 'On Time'    THEN 1 ELSE 0 END) AS on_time,
    SUM(CASE WHEN sh.status = 'Delayed'    THEN 1 ELSE 0 END) AS delayed,
    ROUND(
        SUM(CASE WHEN sh.status = 'On Time' THEN 1.0 ELSE 0 END)
        / COUNT(sh.shipment_id) * 100, 1
    )                                                  AS on_time_rate_pct,
    GROUP_CONCAT(DISTINCT sh.delay_reason)             AS delay_reasons_noted
FROM Shipments sh
WHERE sh.shipment_type = 'Outbound'
  AND sh.actual_date IS NOT NULL
GROUP BY sh.carrier
ORDER BY on_time_rate_pct DESC;


-- ── QUERY 10 ─────────────────────────────────────────────────
-- Full SKU Availability Dashboard
-- Single-view report combining stock level, reorder
-- status, supplier lead time and days cover — the
-- core weekly report a stock analyst would produce.
-- ── ──────────────────────────────────────────────────────────
SELECT
    p.sku,
    p.product_name,
    p.category,
    s.supplier_name,
    SUM(i.quantity_on_hand)                            AS total_stock,
    p.reorder_level,
    ROUND(SUM(ol.quantity_ordered) / 40.0, 1)          AS avg_daily_demand,
    ROUND(
        SUM(i.quantity_on_hand)
        / NULLIF(SUM(ol.quantity_ordered) / 40.0, 0)
    , 0)                                               AS days_cover,
    s.lead_time_days                                   AS supplier_lead_days,
    ROUND(p.unit_cost_gbp * SUM(i.quantity_on_hand), 2) AS stock_cost_gbp,
    CASE
        WHEN SUM(i.quantity_on_hand) = 0 THEN 'OUT OF STOCK'
        WHEN SUM(i.quantity_on_hand) < p.reorder_level * 0.5 THEN 'CRITICAL — ORDER NOW'
        WHEN SUM(i.quantity_on_hand) < p.reorder_level THEN 'LOW — REORDER'
        ELSE 'OK'
    END AS availability_status
FROM Products    p
JOIN Inventory   i  ON p.product_id = i.product_id
JOIN Suppliers   s  ON p.supplier_id = s.supplier_id
LEFT JOIN Order_Lines ol ON p.product_id = ol.product_id
LEFT JOIN Orders      o  ON ol.order_id  = o.order_id
    AND o.status NOT IN ('Cancelled')
    AND o.order_date >= DATE('now', '-40 days')
GROUP BY p.product_id
ORDER BY
    CASE availability_status
        WHEN 'OUT OF STOCK'        THEN 1
        WHEN 'CRITICAL — ORDER NOW' THEN 2
        WHEN 'LOW — REORDER'       THEN 3
        ELSE 4
    END,
    days_cover ASC;
