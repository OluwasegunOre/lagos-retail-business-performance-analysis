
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
