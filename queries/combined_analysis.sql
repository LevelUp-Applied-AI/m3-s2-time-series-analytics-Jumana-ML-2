-- Task 4: Combined Analysis
-- At least two queries combining multiple window functions to answer complex business questions.

/* =========================================================
   Query 1: Category Performance (Growth Rate + Revenue Share)
   Functions used: LAG(), SUM() OVER()
   ========================================================= */
-- This query calculates the MoM growth rate for each product category 
-- AND its percentage share of the total revenue for that specific month.

WITH CategoryMonthlyRevenue AS (
    -- 1. Calculate monthly revenue per category
    SELECT 
        DATE_TRUNC('month', o.order_date)::DATE AS order_month,
        p.category,
        SUM(oi.quantity * oi.unit_price) AS category_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'completed'
    GROUP BY DATE_TRUNC('month', o.order_date), p.category
),
CombinedMetrics AS (
    -- 2. Apply multiple window functions
    SELECT 
        order_month,
        category,
        category_revenue,
        -- Function 1: LAG() to get the previous month's revenue for the SAME category
        LAG(category_revenue) OVER (PARTITION BY category ORDER BY order_month ASC) AS prev_month_revenue,
        
        -- Function 2: SUM() OVER() to get the total revenue of ALL categories in that specific month
        SUM(category_revenue) OVER (PARTITION BY order_month) AS total_monthly_revenue
    FROM CategoryMonthlyRevenue
)
-- 3. Final calculation for growth and share percentages
SELECT 
    order_month,
    category,
    ROUND(category_revenue, 2) AS category_revenue,
    -- Category MoM Growth Rate
    ROUND(((category_revenue - prev_month_revenue) / NULLIF(prev_month_revenue, 0)) * 100, 2) AS category_mom_growth_pct,
    -- Category Share of Total Monthly Revenue
    ROUND((category_revenue / total_monthly_revenue) * 100, 2) AS revenue_share_pct
FROM CombinedMetrics
ORDER BY order_month ASC, category_revenue DESC;


/* =========================================================
   Query 2: Top 3 Products per Category (Rank + Revenue Contribution)
   Functions used: ROW_NUMBER(), SUM() OVER()
   ========================================================= */
-- This query identifies the top 3 best-selling products in each category 
-- and shows how much they contribute to their category's total revenue.

WITH ProductRevenue AS (
    -- 1. Calculate total all-time revenue per product
    SELECT 
        p.category,
        p.name AS product_name,
        SUM(oi.quantity * oi.unit_price) AS product_total_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.status = 'completed'
    GROUP BY p.category, p.name
),
RankedProducts AS (
    -- 2. Apply multiple window functions
    SELECT 
        category,
        product_name,
        product_total_revenue,
        -- Function 1: ROW_NUMBER() to rank products within their category
        ROW_NUMBER() OVER (PARTITION BY category ORDER BY product_total_revenue DESC) AS product_rank,
        
        -- Function 2: SUM() OVER() to get the total revenue of the category
        SUM(product_total_revenue) OVER (PARTITION BY category) AS category_total_revenue
    FROM ProductRevenue
)
-- 3. Filter for Top 3 and calculate contribution
SELECT 
    category,
    product_rank,
    product_name,
    ROUND(product_total_revenue, 2) AS product_total_revenue,
    ROUND((product_total_revenue / category_total_revenue) * 100, 2) AS category_contribution_pct
FROM RankedProducts
WHERE product_rank <= 3
ORDER BY category ASC, product_rank ASC;