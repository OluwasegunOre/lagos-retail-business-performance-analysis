
-- ============================================================
-- LAGOS RETAIL COMPANY
-- BUSINESS PERFORMANCE ANALYSIS
-- Analysis period: January 2024 - December 2025
-- Database: lrc_training
-- Tool: MySQL 8.4
--
-- Purpose:
-- Answer key management questions relating to sales,
-- profitability, customers, branches and operations.
-- ============================================================

USE lrc_training;


-- ============================================================
-- 1. EXECUTIVE BUSINESS PERFORMANCE KPIs
-- ============================================================

-- Calculate the company's overall performance using
-- delivered orders only.
--
-- Each order is first aggregated to one row before
-- discounts are deducted. This prevents order-level
-- discounts from being duplicated across order items.

WITH order_level_sales AS (
    SELECT
        o.order_id,
        o.discount_amount,
        SUM(oi.quantity * oi.unit_price) AS gross_sales,
        SUM(oi.quantity * oi.unit_cost) AS cost_of_goods_sold
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        o.order_id,
        o.discount_amount
)

SELECT
    COUNT(*) AS delivered_orders,

    ROUND(SUM(gross_sales), 2) AS gross_sales,

    ROUND(SUM(discount_amount), 2) AS total_discounts,

    ROUND(
        SUM(gross_sales) - SUM(discount_amount),
        2
    ) AS net_sales,

    ROUND(SUM(cost_of_goods_sold), 2) AS cost_of_goods_sold,

    ROUND(
        SUM(gross_sales)
        - SUM(discount_amount)
        - SUM(cost_of_goods_sold),
        2
    ) AS gross_profit_after_discounts,

    ROUND(
        (
            SUM(gross_sales)
            - SUM(discount_amount)
            - SUM(cost_of_goods_sold)
        ) /
        NULLIF(
            SUM(gross_sales) - SUM(discount_amount),
            0
        ) * 100,
        2
    ) AS gross_profit_margin,

    ROUND(
        SUM(gross_sales) / COUNT(*),
        2
    ) AS gross_average_order_value,

    ROUND(
        (
            SUM(gross_sales) - SUM(discount_amount)
        ) / COUNT(*),
        2
    ) AS net_average_order_value

FROM order_level_sales;


-- ============================================================
-- 2. ORDER STATUS DISTRIBUTION
-- ============================================================

-- Examine the distribution of orders across
-- the different fulfilment statuses.

SELECT
    order_status,
    COUNT(*) AS total_orders,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM orders),
        2
    ) AS percentage_of_orders

FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- ============================================================
-- 3. BRANCH PERFORMANCE ANALYSIS
-- ============================================================

-- Evaluate each branch using order volume, delivery rate,
-- net sales, gross profit and average order value.

WITH branch_order_status AS (
    SELECT
        store_id,
        COUNT(*) AS total_orders,
        SUM(CASE
            WHEN order_status = 'Delivered' THEN 1
            ELSE 0
        END) AS delivered_orders
    FROM orders
    GROUP BY store_id
),

order_level_sales AS (
    SELECT
        o.order_id,
        o.store_id,
        o.discount_amount,
        SUM(oi.quantity * oi.unit_price) AS gross_sales,
        SUM(oi.quantity * oi.unit_cost) AS cogs
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        o.order_id,
        o.store_id,
        o.discount_amount
),

branch_financials AS (
    SELECT
        store_id,
        COUNT(*) AS delivered_orders,
        SUM(gross_sales) AS gross_sales,
        SUM(discount_amount) AS discounts,
        SUM(gross_sales - discount_amount) AS net_sales,
        SUM(cogs) AS cogs,
        SUM(gross_sales - discount_amount - cogs) AS gross_profit
    FROM order_level_sales
    GROUP BY store_id
)

SELECT
    s.store_name,
    bos.total_orders,
    bos.delivered_orders,

    ROUND(
        bos.delivered_orders * 100.0 /
        NULLIF(bos.total_orders, 0),
        2
    ) AS delivery_rate,

    ROUND(bf.net_sales, 2) AS net_sales,
    ROUND(bf.cogs, 2) AS cost_of_goods_sold,
    ROUND(bf.gross_profit, 2) AS gross_profit,

    ROUND(
        bf.gross_profit * 100.0 /
        NULLIF(bf.net_sales, 0),
        2
    ) AS gross_profit_margin,

    ROUND(
        bf.net_sales /
        NULLIF(bf.delivered_orders, 0),
        2
    ) AS net_average_order_value

FROM stores s
INNER JOIN branch_order_status bos
    ON s.store_id = bos.store_id
LEFT JOIN branch_financials bf
    ON s.store_id = bf.store_id

ORDER BY bf.net_sales DESC;


-- ============================================================
-- 4. PRODUCT CATEGORY PROFITABILITY
-- ============================================================

-- Compare product categories using units sold,
-- revenue, cost, gross profit and gross profit margin.
-- These calculations are before order-level discounts.

SELECT
    p.category,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(oi.quantity * oi.unit_price),
        2
    ) AS gross_revenue,

    ROUND(
        SUM(oi.quantity * oi.unit_cost),
        2
    ) AS cost_of_goods_sold,

    ROUND(
        SUM(oi.quantity * (oi.unit_price - oi.unit_cost)),
        2
    ) AS gross_profit,

    ROUND(
        SUM(oi.quantity * (oi.unit_price - oi.unit_cost))
        * 100.0 /
        NULLIF(SUM(oi.quantity * oi.unit_price), 0),
        2
    ) AS gross_profit_margin

FROM order_items oi
INNER JOIN orders o
    ON oi.order_id = o.order_id
INNER JOIN products p
    ON oi.product_id = p.product_id

WHERE o.order_status = 'Delivered'

GROUP BY p.category
ORDER BY gross_revenue DESC;


-- ============================================================
-- 5. CUSTOMER SEGMENT PERFORMANCE
-- ============================================================

-- Compare customer segments by customer count,
-- delivered orders, net sales and average order value.
-- Order-level sales are calculated before joining to
-- customer records to prevent discount duplication.

WITH order_level_sales AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.discount_amount,
        SUM(oi.quantity * oi.unit_price) AS gross_sales
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        o.order_id,
        o.customer_id,
        o.discount_amount
)

SELECT
    c.customer_segment,

    COUNT(DISTINCT c.customer_id) AS total_customers,

    COUNT(DISTINCT ols.order_id) AS delivered_orders,

    ROUND(SUM(ols.gross_sales), 2) AS gross_sales,

    ROUND(SUM(ols.discount_amount), 2) AS total_discounts,

    ROUND(
        SUM(ols.gross_sales) - SUM(ols.discount_amount),
        2
    ) AS net_sales,

    ROUND(
        (
            SUM(ols.gross_sales) - SUM(ols.discount_amount)
        ) / NULLIF(COUNT(DISTINCT ols.order_id), 0),
        2
    ) AS net_average_order_value

FROM customers c
INNER JOIN order_level_sales ols
    ON c.customer_id = ols.customer_id

GROUP BY c.customer_segment
ORDER BY net_sales DESC;


-- ============================================================
-- 6. MONTHLY SALES PERFORMANCE
-- ============================================================

-- Analyse monthly revenue, delivered orders and average
-- order value to identify sales trends.

WITH monthly_sales AS (
    SELECT
        YEAR(o.order_date) AS sales_year,
        MONTH(o.order_date) AS sales_month,
        COUNT(DISTINCT o.order_id) AS delivered_orders,
        SUM(oi.quantity * oi.unit_price) AS gross_sales
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        YEAR(o.order_date),
        MONTH(o.order_date)
)

SELECT
    sales_year,
    sales_month,
    delivered_orders,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(
        gross_sales / NULLIF(delivered_orders, 0),
        2
    ) AS average_order_value
FROM monthly_sales
ORDER BY sales_year, sales_month;


-- ============================================================
-- 7. YEAR-ON-YEAR SALES COMPARISON
-- ============================================================

-- Compare annual delivered sales and order volume.

WITH yearly_sales AS (
    SELECT
        YEAR(o.order_date) AS sales_year,
        COUNT(DISTINCT o.order_id) AS delivered_orders,
        SUM(oi.quantity * oi.unit_price) AS gross_sales
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY YEAR(o.order_date)
)

SELECT
    sales_year,
    delivered_orders,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(
        gross_sales / NULLIF(delivered_orders, 0),
        2
    ) AS average_order_value
FROM yearly_sales
ORDER BY sales_year;


-- ============================================================
-- 8. SALES CHANNEL PERFORMANCE
-- ============================================================

-- Compare sales channels using delivered orders,
-- gross revenue and average order value.

WITH channel_sales AS (
    SELECT
        o.order_id,
        o.sales_channel,
        SUM(oi.quantity * oi.unit_price) AS gross_sales
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        o.order_id,
        o.sales_channel
)

SELECT
    sales_channel,
    COUNT(*) AS delivered_orders,
    ROUND(SUM(gross_sales), 2) AS gross_sales,
    ROUND(
        SUM(gross_sales) / NULLIF(COUNT(*), 0),
        2
    ) AS average_order_value
FROM channel_sales
GROUP BY sales_channel
ORDER BY gross_sales DESC;


-- ============================================================
-- 9. DISCOUNT ANALYSIS
-- ============================================================

-- Evaluate the effect of discounts on delivered sales
-- and gross profit.
-- Discounts are stored at order level and counted once.

WITH order_level_sales AS (
    SELECT
        o.order_id,
        o.discount_amount,
        SUM(oi.quantity * oi.unit_price) AS gross_sales,
        SUM(oi.quantity * oi.unit_cost) AS cogs
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        o.order_id,
        o.discount_amount
)

SELECT
    CASE
        WHEN discount_amount > 0 THEN 'Discounted'
        ELSE 'No Discount'
    END AS discount_category,

    COUNT(*) AS delivered_orders,

    ROUND(SUM(gross_sales), 2) AS gross_sales,

    ROUND(SUM(discount_amount), 2) AS total_discounts,

    ROUND(
        SUM(gross_sales) - SUM(discount_amount),
        2
    ) AS net_sales,

    ROUND(
        SUM(gross_sales)
        - SUM(discount_amount)
        - SUM(cogs),
        2
    ) AS gross_profit_after_discount,

    ROUND(
        (
            SUM(gross_sales)
            - SUM(discount_amount)
            - SUM(cogs)
        ) * 100.0 /
        NULLIF(SUM(gross_sales) - SUM(discount_amount), 0),
        2
    ) AS gross_profit_margin

FROM order_level_sales
GROUP BY discount_category
ORDER BY net_sales DESC;


-- ============================================================
-- 10. PAYMENT ANALYSIS
-- ============================================================

-- Examine payment transaction status, volume and value.
-- Note that payment transactions are not necessarily
-- equivalent to unique orders.

SELECT
    payment_status,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS unique_orders,
    ROUND(SUM(amount), 2) AS total_payment_amount

FROM payments
GROUP BY payment_status
ORDER BY total_transactions DESC;


-- ============================================================
-- 11. PRODUCT RETURNS ANALYSIS
-- ============================================================

-- Examine returns by status, including return records,
-- returned units and recorded refund amounts.
-- Recorded refund amounts are not proof of refunds paid.

SELECT
    return_status,
    COUNT(*) AS return_records,
    SUM(quantity_returned) AS units_returned,
    ROUND(SUM(refund_amount), 2) AS recorded_refund_amount

FROM returns
GROUP BY return_status
ORDER BY return_records DESC;


-- ============================================================
-- 12. SALES REPRESENTATIVE PERFORMANCE
-- ============================================================

-- Evaluate sales representatives using delivered orders,
-- revenue, cost, gross profit and profit margin.

WITH order_level_sales AS (
    SELECT
        o.order_id,
        o.sales_rep_id,
        SUM(oi.quantity * oi.unit_price) AS gross_sales,
        SUM(oi.quantity * oi.unit_cost) AS cogs
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
      AND o.sales_rep_id IS NOT NULL
    GROUP BY
        o.order_id,
        o.sales_rep_id
),

rep_performance AS (
    SELECT
        sales_rep_id,
        COUNT(*) AS delivered_orders,
        SUM(gross_sales) AS gross_sales,
        SUM(cogs) AS cogs,
        SUM(gross_sales - cogs) AS gross_profit
    FROM order_level_sales
    GROUP BY sales_rep_id
)

SELECT
    CONCAT(e.first_name, ' ', e.last_name) AS sales_representative,

    rp.delivered_orders,

    ROUND(rp.gross_sales, 2) AS gross_sales,

    ROUND(rp.cogs, 2) AS cost_of_goods_sold,

    ROUND(rp.gross_profit, 2) AS gross_profit,

    ROUND(
        rp.gross_profit * 100.0 /
        NULLIF(rp.gross_sales, 0),
        2
    ) AS gross_profit_margin

FROM rep_performance rp
INNER JOIN employees e
    ON rp.sales_rep_id = e.employee_id

ORDER BY rp.gross_profit DESC;
