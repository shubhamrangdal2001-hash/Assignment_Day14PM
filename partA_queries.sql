-- ============================================================
-- Part A: Concept Application
-- Day 14 PM Take-Home Assignment
-- -----------------------------------------------
-- A1: Running Total - Cumulative Revenue per Category ordered by date
-- -----------------------------------------------
Use mysql;
SELECT
    category,
    order_date,
    revenue,
    SUM(revenue) OVER (
        PARTITION BY category
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue
FROM orders
ORDER BY category, order_date;


-- -----------------------------------------------
-- A2: Top-3 Customers by Revenue per City using ROW_NUMBER()
-- -----------------------------------------------

WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.city,
        SUM(o.revenue) AS total_revenue
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.customer_name, c.city
),
ranked AS (
    SELECT
        customer_id,
        customer_name,
        city,
        total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY city
            ORDER BY total_revenue DESC
        ) AS rn
    FROM customer_revenue
)
SELECT customer_id, customer_name, city, total_revenue
FROM ranked
WHERE rn <= 3
ORDER BY city, total_revenue DESC;


-- -----------------------------------------------
-- A3: Month-over-Month Revenue Change % using LAG; flag < -5%
-- -----------------------------------------------

WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', order_date) AS month,
        SUM(revenue) AS total_revenue
    FROM orders
    GROUP BY DATE_TRUNC('month', order_date)
),
mom_growth AS (
    SELECT
        month,
        total_revenue,
        LAG(total_revenue) OVER (ORDER BY month) AS prev_month_revenue,
        ROUND(
            (total_revenue - LAG(total_revenue) OVER (ORDER BY month))
            / NULLIF(LAG(total_revenue) OVER (ORDER BY month), 0) * 100,
            2
        ) AS mom_pct_change
    FROM monthly_revenue
)
SELECT
    month,
    total_revenue,
    prev_month_revenue,
    mom_pct_change,
    CASE
        WHEN mom_pct_change < -5 THEN 'FLAG: Drop > 5%'
        ELSE 'OK'
    END AS status
FROM mom_growth
ORDER BY month;


-- -----------------------------------------------
-- A4: Multi-CTE - Departments where ALL employees earn above company average
-- -----------------------------------------------

WITH company_avg AS (
    SELECT AVG(salary) AS avg_salary
    FROM employees
),
dept_min_salary AS (
    SELECT
        department_id,
        MIN(salary) AS min_salary_in_dept
    FROM employees
    GROUP BY department_id
)
SELECT
    d.department_id,
    d.department_name,
    dm.min_salary_in_dept,
    ca.avg_salary
FROM dept_min_salary dm
JOIN company_avg ca ON dm.min_salary_in_dept > ca.avg_salary
JOIN departments d ON d.department_id = dm.department_id
ORDER BY d.department_name;


-- -----------------------------------------------
-- A5: 2nd Highest Salary per Department WITHOUT window functions (correlated subquery)
-- -----------------------------------------------

SELECT
    e1.department_id,
    e1.name,
    e1.salary
FROM employees e1
WHERE (
    SELECT COUNT(DISTINCT e2.salary)
    FROM employees e2
    WHERE e2.department_id = e1.department_id
      AND e2.salary > e1.salary
) = 1
ORDER BY e1.department_id, e1.salary DESC;
