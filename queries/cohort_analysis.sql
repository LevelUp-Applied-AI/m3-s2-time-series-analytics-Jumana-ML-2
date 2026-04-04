-- Task 1: Cohort Analysis
-- Define customer cohorts by first-purchase month and analyze retention rates (30, 60, and 90 days).

WITH RankedOrders AS (
    -- 1. Rank orders for each customer to identify their very first purchase.
    -- We only consider 'completed' orders to avoid counting cancelled/returned items as first purchases.
    SELECT 
        customer_id,
        order_date,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date ASC) as rn
    FROM orders
    WHERE status = 'completed' 
),
FirstPurchases AS (
    -- 2. Extract the month of the first order to define the customer's cohort.
    SELECT 
        customer_id,
        order_date AS first_order_date,
        DATE_TRUNC('month', order_date)::DATE AS cohort_month
    FROM RankedOrders
    WHERE rn = 1
),
CohortSizes AS (
    -- 3. Calculate the total number of unique customers in each monthly cohort.
    SELECT 
        cohort_month,
        COUNT(DISTINCT customer_id) AS total_customers
    FROM FirstPurchases
    GROUP BY cohort_month
),
RetentionData AS (
    -- 4. Join subsequent orders to calculate the number of days since the first purchase.
    SELECT 
        fp.cohort_month,
        fp.customer_id,
        (o.order_date::DATE - fp.first_order_date::DATE) AS days_since_first_order
    FROM FirstPurchases fp
    JOIN orders o ON fp.customer_id = o.customer_id
    WHERE o.status = 'completed' -- Ensure repeat orders are also successful
      AND o.order_date > fp.first_order_date
)

-- 5. Final Report: Calculate retention percentages for 30, 60, and 90-day windows.
SELECT 
    cs.cohort_month,
    cs.total_customers,
    
    ROUND(COUNT(DISTINCT CASE WHEN r.days_since_first_order <= 30 THEN r.customer_id END) * 100.0 / cs.total_customers, 2) AS retention_30_days_pct,
    
    ROUND(COUNT(DISTINCT CASE WHEN r.days_since_first_order <= 60 THEN r.customer_id END) * 100.0 / cs.total_customers, 2) AS retention_60_days_pct,
    
    ROUND(COUNT(DISTINCT CASE WHEN r.days_since_first_order <= 90 THEN r.customer_id END) * 100.0 / cs.total_customers, 2) AS retention_90_days_pct

FROM CohortSizes cs
LEFT JOIN RetentionData r ON cs.cohort_month = r.cohort_month
GROUP BY 
    cs.cohort_month, 
    cs.total_customers
ORDER BY 
    cs.cohort_month ASC;