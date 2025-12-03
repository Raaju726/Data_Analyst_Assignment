-- ===========================================
-- CLINIC QUERIES (PART B)
-- ===========================================

-- 1. Revenue from each sales channel for a given year
SELECT 
    sales_channel,
    SUM(amount) AS total_revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;

-- 2. Top 10 most valuable customers for a given year
SELECT 
    uid,
    SUM(amount) AS total_spent
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- 3. Month-wise revenue, expense, profit, status
WITH revenue AS (
    SELECT MONTH(datetime) AS month_no, SUM(amount) AS rev
    FROM clinic_sales WHERE YEAR(datetime) = 2021
    GROUP BY month_no
),
exp AS (
    SELECT MONTH(datetime) AS month_no, SUM(amount) AS cost
    FROM expenses WHERE YEAR(datetime) = 2021
    GROUP BY month_no
)
SELECT 
    COALESCE(r.month_no, e.month_no) AS month_no,
    COALESCE(r.rev, 0) AS revenue,
    COALESCE(e.cost, 0) AS expense,
    COALESCE(r.rev, 0) - COALESCE(e.cost, 0) AS profit,
    CASE WHEN COALESCE(r.rev, 0) - COALESCE(e.cost, 0) > 0 
        THEN 'profitable' ELSE 'not-profitable' END AS status
FROM revenue r
FULL OUTER JOIN exp e ON r.month_no = e.month_no
ORDER BY month_no;

-- 4. Most profitable clinic per city for a given month
WITH profit AS (
    SELECT 
        cs.cid,
        c.city,
        MONTH(cs.datetime) AS month_no,
        SUM(cs.amount) -
        (SELECT COALESCE(SUM(ex.amount),0)
         FROM expenses ex
         WHERE ex.cid = cs.cid 
           AND MONTH(ex.datetime) = MONTH(cs.datetime)
           AND YEAR(ex.datetime) = YEAR(cs.datetime)) AS net_profit
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    WHERE YEAR(cs.datetime) = 2021
    GROUP BY cs.cid, c.city, month_no
),
ranked AS (
    SELECT *,
        RANK() OVER (PARTITION BY city, month_no ORDER BY net_profit DESC) AS rnk
    FROM profit
)
SELECT city, month_no, cid, net_profit
FROM ranked
WHERE rnk = 1;

-- 5. Second least profitable clinic per state for a given month
WITH profit AS (
    SELECT 
        cs.cid,
        c.state,
        MONTH(cs.datetime) AS month_no,
        SUM(cs.amount) -
        (SELECT COALESCE(SUM(ex.amount),0)
         FROM expenses ex
         WHERE ex.cid = cs.cid 
           AND MONTH(ex.datetime) = MONTH(cs.datetime)
           AND YEAR(ex.datetime) = YEAR(cs.datetime)) AS net_profit
    FROM clinic_sales cs
    JOIN clinics c ON cs.cid = c.cid
    WHERE YEAR(cs.datetime) = 2021
    GROUP BY cs.cid, c.state, month_no
),
ranked AS (
    SELECT *,
        DENSE_RANK() OVER (PARTITION BY state, month_no ORDER BY net_profit ASC) AS rnk
    FROM profit
)
SELECT state, month_no, cid, net_profit
FROM ranked
WHERE rnk = 2;
