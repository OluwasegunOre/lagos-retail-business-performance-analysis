
-- ============================================================
-- LAGOS RETAIL COMPANY
-- DATA EXPLORATION
-- Database: lrc_training
-- Tool: MySQL 8.4
-- ============================================================

USE lrc_training;


-- ============================================================
-- 1. DATABASE TABLES
-- ============================================================

SHOW TABLES;


-- ============================================================
-- 2. TABLE RECORD COUNTS
-- ============================================================

SELECT 'customers' AS table_name, COUNT(*) AS total_records
FROM customers

UNION ALL

SELECT 'employees', COUNT(*) FROM employees

UNION ALL

SELECT 'order_items', COUNT(*) FROM order_items

UNION ALL

SELECT 'orders', COUNT(*) FROM orders

UNION ALL

SELECT 'payments', COUNT(*) FROM payments

UNION ALL

SELECT 'products', COUNT(*) FROM products

UNION ALL

SELECT 'returns', COUNT(*) FROM returns

UNION ALL

SELECT 'stores', COUNT(*) FROM stores;


-- ============================================================
-- 3. ORDER DATE RANGE
-- ============================================================

SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(*) AS total_orders
FROM orders;


-- ============================================================
-- 4. ORDER STATUS DISTRIBUTION
-- ============================================================

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- ============================================================
-- 5. SALES CHANNEL DISTRIBUTION
-- ============================================================

SELECT
    sales_channel,
    COUNT(*) AS total_orders
FROM orders
GROUP BY sales_channel
ORDER BY total_orders DESC;

