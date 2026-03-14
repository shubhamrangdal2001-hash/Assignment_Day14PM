-- ============================================================
-- Part B: Stretch Problem - Recursive CTEs
-- Day 14 PM Take-Home Assignment
-- ============================================================

-- Schema assumed:
-- orders(order_id, order_date, revenue)


-- -----------------------------------------------
-- B1: Generate numbers 1 to 100 using a recursive CTE
-- -----------------------------------------------

WITH RECURSIVE number_series AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1
    FROM number_series
    WHERE n < 100
)
SELECT n FROM number_series;


-- -----------------------------------------------
-- B2: Fill in missing dates in a sparse time series
--     (dates with no orders appear with revenue = 0)
-- -----------------------------------------------

WITH RECURSIVE date_series AS (
    SELECT MIN(order_date) AS dt
    FROM orders
    UNION ALL
    SELECT dt + INTERVAL '1 day'
    FROM date_series
    WHERE dt < (SELECT MAX(order_date) FROM orders)
),
daily_revenue AS (
    SELECT
        order_date,
        SUM(revenue) AS total_revenue
    FROM orders
    GROUP BY order_date
)
SELECT
    ds.dt AS order_date,
    COALESCE(dr.total_revenue, 0) AS revenue
FROM date_series ds
LEFT JOIN daily_revenue dr ON dr.order_date = ds.dt
ORDER BY ds.dt;
