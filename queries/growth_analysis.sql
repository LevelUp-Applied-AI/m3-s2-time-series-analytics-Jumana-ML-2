-- Task 2: Growth Analysis
-- Compute Month-over-Month (MoM) and Quarter-over-Quarter (QoQ) growth rates for revenue and orders.
-- We use LAG window function to compare current period performance with the previous period.

/* =========================================================
   Part 1: Month-over-Month (MoM) Growth
   ========================================================= */
WITH MonthlyMetrics AS (
    -- 1. Calculate total completed orders and total revenue per month.
    SELECT 
        DATE_TRUNC('month', o.order_date)::DATE AS order_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY DATE_TRUNC('month', o.order_date)
),
MonthlyGrowth AS (
    -- 2. Use LAG() to get the previous month's orders and revenue.
    SELECT 
        order_month,
        total_orders,
        LAG(total_orders) OVER (ORDER BY order_month ASC) AS prev_month_orders,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY order_month ASC) AS prev_month_revenue
    FROM MonthlyMetrics
)
-- 3. Calculate the MoM percentage change.
-- Formula: ((Current - Previous) / Previous) * 100
-- NULLIF is used to prevent division by zero errors.
SELECT 
    order_month,
    total_orders,
    prev_month_orders,
    ROUND(((total_orders - prev_month_orders)::NUMERIC / NULLIF(prev_month_orders, 0)) * 100, 2) AS orders_mom_growth_pct,
    total_revenue,
    prev_month_revenue,
    ROUND(((total_revenue - prev_month_revenue) / NULLIF(prev_month_revenue, 0)) * 100, 2) AS revenue_mom_growth_pct
FROM MonthlyGrowth
ORDER BY order_month ASC;


/* =========================================================
   Part 2: Quarter-over-Quarter (QoQ) Growth
   ========================================================= */
WITH QuarterlyMetrics AS (
    -- 1. Calculate total completed orders and total revenue per quarter.
    SELECT 
        DATE_TRUNC('quarter', o.order_date)::DATE AS order_quarter,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY DATE_TRUNC('quarter', o.order_date)
),
QuarterlyGrowth AS (
    -- 2. Use LAG() to get the previous quarter's orders and revenue.
    SELECT 
        order_quarter,
        total_orders,
        LAG(total_orders) OVER (ORDER BY order_quarter ASC) AS prev_quarter_orders,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY order_quarter ASC) AS prev_quarter_revenue
    FROM QuarterlyMetrics
)
-- 3. Calculate the QoQ percentage change.
SELECT 
    order_quarter,
    total_orders,
    prev_quarter_orders,
    ROUND(((total_orders - prev_quarter_orders)::NUMERIC / NULLIF(prev_quarter_orders, 0)) * 100, 2) AS orders_qoq_growth_pct,
    total_revenue,
    prev_quarter_revenue,
    ROUND(((total_revenue - prev_quarter_revenue) / NULLIF(prev_quarter_revenue, 0)) * 100, 2) AS revenue_qoq_growth_pct
FROM QuarterlyGrowth
ORDER BY order_quarter ASC;