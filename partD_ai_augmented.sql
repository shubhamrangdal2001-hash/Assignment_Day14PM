-- ============================================================
-- Part D: AI-Augmented Task
-- Day 14 PM Take-Home Assignment
-- AI Prompt used:
-- "Give me 3 SQL interview questions at senior data engineer level
--  involving window functions or CTEs. Include the expected answer
--  and a common mistake candidates make."
-- ============================================================

-- Schema assumed:
-- sales(sale_id, employee_id, sale_date, amount)
-- employees(employee_id, name, department, salary, hire_date)
-- orders(order_id, customer_id, order_date, revenue)


-- -----------------------------------------------
-- AI Q1: For each employee, show their salary and their percentile
--        rank within their department.
-- Expected: Use PERCENT_RANK() or NTILE()
-- Common Mistake: Using RANK() / total count manually instead of PERCENT_RANK()
-- -----------------------------------------------

SELECT
    name,
    department,
    salary,
    ROUND(PERCENT_RANK() OVER (
        PARTITION BY department
        ORDER BY salary
    ) * 100, 2) AS salary_percentile
FROM employees
ORDER BY department, salary;


-- -----------------------------------------------
-- AI Q2: Find employees whose salary is in the top 10% of all salaries
--        but bottom 50% within their own department.
-- Expected: Use NTILE or PERCENT_RANK twice in a subquery/CTE
-- Common Mistake: Filtering in WHERE instead of computing in subquery first
-- -----------------------------------------------

WITH ranked AS (
    SELECT
        name,
        department,
        salary,
        PERCENT_RANK() OVER (ORDER BY salary) AS global_pct,
        PERCENT_RANK() OVER (PARTITION BY department ORDER BY salary) AS dept_pct
    FROM employees
)
SELECT name, department, salary
FROM ranked
WHERE global_pct >= 0.90
  AND dept_pct < 0.50;


-- -----------------------------------------------
-- AI Q3: Using a CTE, calculate the 7-day rolling average revenue
--        and identify days where actual revenue dropped more than 20%
--        below the rolling average.
-- Expected: Use AVG() with ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
-- Common Mistake: Using RANGE instead of ROWS, which handles duplicates differently
-- -----------------------------------------------

WITH daily_revenue AS (
    SELECT
        order_date,
        SUM(revenue) AS daily_rev
    FROM orders
    GROUP BY order_date
),
rolling AS (
    SELECT
        order_date,
        daily_rev,
        AVG(daily_rev) OVER (
            ORDER BY order_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS rolling_7day_avg
    FROM daily_revenue
)
SELECT
    order_date,
    daily_rev,
    ROUND(rolling_7day_avg, 2) AS rolling_avg,
    ROUND((daily_rev - rolling_7day_avg) / NULLIF(rolling_7day_avg, 0) * 100, 2) AS pct_diff
FROM rolling
WHERE daily_rev < rolling_7day_avg * 0.80
ORDER BY order_date;
