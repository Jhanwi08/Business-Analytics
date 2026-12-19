-- ============================================================================
-- BUSINESS OPERATIONS & SALES ANALYTICS ENGINE (COMPLETE SQL SCRIPT)
-- Compatible with: SQLite Online, DB Fiddle, PostgreSQL, MySQL 8.0+
-- ============================================================================

-- 1. CLEANUP EXISTING OBJECTS
DROP VIEW IF EXISTS vw_order_analytics;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- 2. CREATE TABLES (3NF NORMALIZED SCHEMA)
CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    customer_type VARCHAR(20) CHECK (customer_type IN ('Regular', 'New', 'VIP')),
    registration_date DATE NOT NULL
);

CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    opening_stock INT NOT NULL CHECK (opening_stock >= 0),
    reorder_level INT NOT NULL CHECK (reorder_level >= 0)
);

CREATE TABLE orders (
    order_id VARCHAR(10) PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id VARCHAR(10) NOT NULL,
    product_id VARCHAR(10) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    order_status VARCHAR(20) NOT NULL CHECK (order_status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),
    payment_status VARCHAR(20) NOT NULL CHECK (payment_status IN ('Paid', 'Unpaid', 'Partially Paid')),
    payment_method VARCHAR(30) NOT NULL CHECK (payment_method IN ('UPI', 'Cash', 'Card', 'Net Banking')),
    expected_delivery DATE NOT NULL,
    actual_delivery DATE NULL,
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_product FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 3. INSERT MASTER & TRANSACTIONAL DATA (OCT - DEC 2026)
INSERT INTO customers VALUES
('CUST001', 'Aarav Sharma', 'Mumbai', '9000000001', 'Regular', '2026-01-12'),
('CUST002', 'Priya Verma', 'Pune', '9000000002', 'New', '2026-02-05'),
('CUST003', 'Rohan Singh', 'Navi Mumbai', '9000000003', 'Regular', '2026-02-18'),
('CUST004', 'Ananya Das', 'Thane', '9000000004', 'New', '2026-03-02'),
('CUST005', 'Kabir Mehta', 'Mumbai', '9000000005', 'Regular', '2026-03-15'),
('CUST006', 'Meera Nair', 'Pune', '9000000006', 'New', '2026-04-07'),
('CUST007', 'Ishaan Gupta', 'Thane', '9000000007', 'Regular', '2026-04-20'),
('CUST008', 'Sana Khan', 'Navi Mumbai', '9000000008', 'New', '2026-05-09');

INSERT INTO products VALUES
('PRD001', 'Wireless Mouse', 'Electronics', 650.00, 80, 15),
('PRD002', 'USB Keyboard', 'Electronics', 950.00, 60, 12),
('PRD003', 'Water Bottle', 'Home & Kitchen', 350.00, 100, 20),
('PRD004', 'Notebook Pack', 'Stationery', 220.00, 150, 30),
('PRD005', 'Desk Organizer', 'Home & Kitchen', 480.00, 55, 10),
('PRD006', 'Laptop Sleeve', 'Accessories', 799.00, 45, 10),
('PRD007', 'USB Hub', 'Electronics', 1100.00, 35, 8),
('PRD008', 'Pen Set', 'Stationery', 150.00, 200, 40);

INSERT INTO orders VALUES
('ORD1001', '2026-10-02', 'CUST001', 'PRD001', 2, 'Delivered', 'Paid', 'UPI', '2026-10-06', '2026-10-05'),
('ORD1002', '2026-10-04', 'CUST002', 'PRD004', 5, 'Delivered', 'Paid', 'Card', '2026-10-09', '2026-10-08'),
('ORD1003', '2026-10-08', 'CUST003', 'PRD007', 1, 'Shipped', 'Paid', 'UPI', '2026-10-14', NULL),
('ORD1004', '2026-10-12', 'CUST004', 'PRD003', 3, 'Pending', 'Unpaid', 'Cash', '2026-10-18', NULL),
('ORD1005', '2026-10-15', 'CUST005', 'PRD002', 2, 'Delivered', 'Paid', 'Net Banking', '2026-10-20', '2026-10-19'),
('ORD1006', '2026-11-01', 'CUST006', 'PRD006', 1, 'Processing', 'Partially Paid', 'UPI', '2026-11-07', NULL),
('ORD1007', '2026-11-03', 'CUST007', 'PRD005', 2, 'Delivered', 'Paid', 'Card', '2026-11-09', '2026-11-08'),
('ORD1008', '2026-11-07', 'CUST008', 'PRD008', 10, 'Cancelled', 'Unpaid', 'Cash', '2026-11-12', NULL),
('ORD1009', '2026-11-11', 'CUST001', 'PRD003', 4, 'Pending', 'Unpaid', 'UPI', '2026-11-17', NULL),
('ORD1010', '2026-11-15', 'CUST002', 'PRD001', 3, 'Delivered', 'Paid', 'Card', '2026-11-21', '2026-11-20'),
('ORD1011', '2026-12-02', 'CUST003', 'PRD004', 8, 'Shipped', 'Paid', 'UPI', '2026-12-08', NULL),
('ORD1012', '2026-12-05', 'CUST004', 'PRD007', 2, 'Processing', 'Partially Paid', 'Net Banking', '2026-12-11', NULL);

-- ============================================================================
-- 4. ANALYTICAL & OPERATIONAL QUERIES
-- ============================================================================

-- Q1: Executive KPI Summary
SELECT 
    COUNT(o.order_id) AS total_orders,
    SUM(o.quantity * p.unit_price) AS gross_order_value,
    SUM(CASE WHEN o.order_status = 'Delivered' THEN o.quantity * p.unit_price ELSE 0 END) AS realized_revenue,
    SUM(CASE WHEN o.order_status <> 'Cancelled' THEN o.quantity * p.unit_price ELSE 0 END) AS active_pipeline,
    SUM(CASE WHEN o.order_status <> 'Cancelled' AND o.payment_status <> 'Paid' THEN o.quantity * p.unit_price ELSE 0 END) AS uncollected_balance
FROM orders o
JOIN products p ON o.product_id = p.product_id;

-- Q2: Monthly Revenue & MoM Pipeline Growth (CTE + LAG)
WITH monthly_metrics AS (
    SELECT 
        SUBSTR(CAST(o.order_date AS VARCHAR(10)), 1, 7) AS order_month,
        COUNT(o.order_id) AS active_orders,
        SUM(o.quantity * p.unit_price) AS active_pipeline,
        SUM(CASE WHEN o.order_status = 'Delivered' THEN o.quantity * p.unit_price ELSE 0 END) AS delivered_revenue
    FROM orders o
    JOIN products p ON o.product_id = p.product_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY SUBSTR(CAST(o.order_date AS VARCHAR(10)), 1, 7)
)
SELECT 
    order_month,
    active_orders,
    active_pipeline,
    delivered_revenue,
    ROUND((delivered_revenue * 100.0) / NULLIF(active_pipeline, 0), 1) AS realization_pct,
    active_pipeline - LAG(active_pipeline) OVER (ORDER BY order_month) AS mom_pipeline_change
FROM monthly_metrics
ORDER BY order_month;

-- Q3: Top-Selling Product per Category (DENSE_RANK)
WITH product_sales AS (
    SELECT 
        p.category,
        p.product_name,
        SUM(o.quantity) AS units_ordered,
        SUM(o.quantity * p.unit_price) AS category_revenue,
        DENSE_RANK() OVER (PARTITION BY p.category ORDER BY SUM(o.quantity * p.unit_price) DESC) AS rnk
    FROM products p
    JOIN orders o ON p.product_id = o.product_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY p.category, p.product_name
)
SELECT category, product_name, units_ordered, category_revenue
FROM product_sales
WHERE rnk = 1
ORDER BY category_revenue DESC;

-- Q4: Live Inventory Reconciliation (Sold vs. Reserved vs. Available Stock)
SELECT 
    p.product_id,
    p.product_name,
    p.opening_stock,
    COALESCE(SUM(CASE WHEN o.order_status = 'Delivered' THEN o.quantity ELSE 0 END), 0) AS units_sold,
    COALESCE(SUM(CASE WHEN o.order_status NOT IN ('Delivered', 'Cancelled') THEN o.quantity ELSE 0 END), 0) AS reserved_units,
    p.opening_stock - COALESCE(SUM(CASE WHEN o.order_status <> 'Cancelled' THEN o.quantity ELSE 0 END), 0) AS available_stock,
    CASE 
        WHEN (p.opening_stock - COALESCE(SUM(CASE WHEN o.order_status <> 'Cancelled' THEN o.quantity ELSE 0 END), 0)) <= 0 THEN 'Out of Stock'
        WHEN (p.opening_stock - COALESCE(SUM(CASE WHEN o.order_status <> 'Cancelled' THEN o.quantity ELSE 0 END), 0)) <= p.reorder_level THEN 'Low Stock - Reorder'
        ELSE 'Stock Available'
    END AS stock_status
FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id
GROUP BY p.product_id, p.product_name, p.opening_stock, p.reorder_level
ORDER BY available_stock ASC;

-- Q5: Overdue Delivery & SLA Bottleneck Tracker
SELECT 
    o.order_id,
    c.customer_name,
    c.city,
    p.product_name,
    o.order_status,
    o.expected_delivery,
    o.actual_delivery,
    CASE 
        WHEN o.order_status = 'Cancelled' THEN 'Cancelled'
        WHEN o.actual_delivery IS NOT NULL AND o.actual_delivery <= o.expected_delivery THEN 'On Time'
        WHEN o.actual_delivery IS NOT NULL AND o.actual_delivery > o.expected_delivery THEN 'Delayed'
        WHEN '2026-12-18' > o.expected_delivery THEN 'Overdue'
        ELSE 'In Transit'
    END AS delivery_flag
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id
ORDER BY delivery_flag DESC, o.expected_delivery;

-- Q6: Exception & Data Integrity Audit
SELECT 
    o.order_id,
    o.order_status,
    o.payment_status,
    o.actual_delivery,
    CASE 
        WHEN o.order_status = 'Delivered' AND o.actual_delivery IS NULL THEN 'Exception: Delivered missing actual date'
        WHEN o.order_status = 'Delivered' AND o.payment_status <> 'Paid' THEN 'Exception: Delivered but unpaid'
        WHEN o.order_status = 'Cancelled' AND o.payment_status = 'Paid' THEN 'Exception: Refund required'
        ELSE 'OK'
    END AS audit_flag
FROM orders o
WHERE (o.order_status = 'Delivered' AND (o.actual_delivery IS NULL OR o.payment_status <> 'Paid'))
   OR (o.order_status = 'Cancelled' AND o.payment_status = 'Paid');

-- Q7: Production Reporting View (Single Source of Truth)
CREATE VIEW vw_order_analytics AS
SELECT 
    o.order_id,
    o.order_date,
    SUBSTR(CAST(o.order_date AS VARCHAR(10)), 1, 7) AS order_month,
    c.customer_name,
    c.city,
    p.product_name,
    p.category,
    o.quantity,
    p.unit_price,
    (o.quantity * p.unit_price) AS order_value,
    o.order_status,
    o.payment_status,
    o.payment_method
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id;

-- Preview the Reporting View
SELECT * FROM vw_order_analytics;
