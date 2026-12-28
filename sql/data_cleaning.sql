
USE lrc_training;

-- =====================================================
-- LAGOS RETAIL COMPANY
-- DATA QUALITY CHECKS AND VALIDATION
-- =====================================================


-- 1. CHECK FOR DUPLICATE PRIMARY IDENTIFIERS

SELECT order_id, COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;


-- 2. CHECK FOR MISSING CRITICAL VALUES

SELECT
    SUM(customer_id IS NULL) AS missing_customer_ids,
    SUM(store_id IS NULL) AS missing_store_ids,
    SUM(order_date IS NULL) AS missing_order_dates,
    SUM(order_status IS NULL) AS missing_order_statuses
FROM orders;

SELECT
    SUM(order_id IS NULL) AS missing_order_ids,
    SUM(product_id IS NULL) AS missing_product_ids,
    SUM(quantity IS NULL) AS missing_quantities,
    SUM(unit_price IS NULL) AS missing_unit_prices,
    SUM(unit_cost IS NULL) AS missing_unit_costs
FROM order_items;


-- 3. CHECK FOR INVALID NUMERIC VALUES

SELECT *
FROM order_items
WHERE quantity <= 0
   OR unit_price < 0
   OR unit_cost < 0;

SELECT *
FROM orders
WHERE shipping_fee < 0
   OR discount_amount < 0;

SELECT *
FROM payments
WHERE amount < 0;

SELECT *
FROM returns
WHERE quantity_returned <= 0
   OR refund_amount < 0;


-- 4. CHECK FOR UNMATCHED CUSTOMER REFERENCES

SELECT o.*
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 5. CHECK FOR UNMATCHED STORE REFERENCES

SELECT o.*
FROM orders o
LEFT JOIN stores s
    ON o.store_id = s.store_id
WHERE s.store_id IS NULL;


-- 6. CHECK FOR UNMATCHED PRODUCT REFERENCES

SELECT oi.*
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- 7. CHECK FOR ORDER ITEMS WITHOUT MATCHING ORDERS

SELECT oi.*
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- 8. CHECK FOR UNMATCHED SALES REPRESENTATIVES

SELECT o.*
FROM orders o
LEFT JOIN employees e
    ON o.sales_rep_id = e.employee_id
WHERE o.sales_rep_id IS NOT NULL
  AND e.employee_id IS NULL;


-- 9. CHECK FOR INVALID ORDER DATES

SELECT *
FROM orders
WHERE order_date > CURRENT_TIMESTAMP;


-- 10. CHECK DISTINCT ORDER STATUS VALUES

SELECT DISTINCT order_status
FROM orders
ORDER BY order_status;


-- 11. CHECK DISTINCT PAYMENT STATUS VALUES

SELECT DISTINCT payment_status
FROM payments
ORDER BY payment_status;


-- 12. CHECK DISTINCT RETURN STATUS VALUES

SELECT DISTINCT return_status
FROM returns
ORDER BY return_status;

