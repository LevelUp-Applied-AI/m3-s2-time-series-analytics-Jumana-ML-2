-- Task 3: Trend Analysis
-- Calculate 7-day and 30-day moving averages for daily revenue to identify overall trend patterns.
-- We use window frame specifications (ROWS BETWEEN) to smooth out daily fluctuations.

WITH DailyRevenue AS (
    -- 1. Calculate the total revenue for each day (for completed orders only).
    SELECT 
        o.order_date::DATE AS order_date,
        SUM(oi.quantity * oi.unit_price) AS daily_total_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status = 'completed'
    GROUP BY o.order_date::DATE
),
MovingAverages AS (
    -- 2. Calculate the rolling/moving averages using window frames.
    SELECT 
        order_date,
        daily_total_revenue,
        
        -- 7-Day Moving Average: Average of the current day and the 6 preceding days.
        AVG(daily_total_revenue) OVER (
            ORDER BY order_date ASC 
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS moving_avg_7d,
        
        -- 30-Day Moving Average: Average of the current day and the 29 preceding days.
        AVG(daily_total_revenue) OVER (
            ORDER BY order_date ASC 
            ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
        ) AS moving_avg_30d
        
    FROM DailyRevenue
)
-- 3. Final Output: Round the results for a cleaner executive report presentation.
SELECT 
    order_date,
    ROUND(daily_total_revenue, 2) AS daily_revenue,
    ROUND(moving_avg_7d, 2) AS moving_avg_7d,
    ROUND(moving_avg_30d, 2) AS moving_avg_30d
FROM MovingAverages
ORDER BY order_date ASC;