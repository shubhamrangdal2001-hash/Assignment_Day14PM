-- ============================================================
-- Part C: Interview Ready
-- Day 14 PM Take-Home Assignment
-- ============================================================

-- Schema assumed:
-- transactions(user_id, transaction_date, amount)
-- employees(employee_id, name, salary, department)


-- -----------------------------------------------
-- C2: Users who made a purchase in 3 or more consecutive months
-- -----------------------------------------------

WITH monthly_purchases AS (
    SELECT
        user_id,
        DATE_TRUNC('month', transaction_date) AS txn_month
    FROM transactions
    GROUP BY user_id, DATE_TRUNC('month', transaction_date)
),
lagged AS (
    SELECT
        user_id,
        txn_month,
        LAG(txn_month, 1) OVER (PARTITION BY user_id ORDER BY txn_month) AS prev_month_1,
        LAG(txn_month, 2) OVER (PARTITION BY user_id ORDER BY txn_month) AS prev_month_2
    FROM monthly_purchases
)
SELECT DISTINCT user_id
FROM lagged
WHERE
    txn_month = prev_month_1 + INTERVAL '1 month'
    AND prev_month_1 = prev_month_2 + INTERVAL '1 month';


-- -----------------------------------------------
-- C3: Rewrite correlated subquery as a window function
-- -----------------------------------------------

-- Original correlated subquery (slow - O(n^2)):
-- SELECT name, salary
-- FROM employees e1
-- WHERE salary > (
--     SELECT AVG(salary)
--     FROM employees e2
--     WHERE e2.department = e1.department
-- );

-- Rewritten using window function (efficient):
SELECT name, salary
FROM (
    SELECT
        name,
        salary,
        department,
        AVG(salary) OVER (PARTITION BY department) AS dept_avg
    FROM employees
) dept_stats
WHERE salary > dept_avg;
