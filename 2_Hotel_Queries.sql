-- ===========================================
-- HOTEL QUERIES (PART A)
-- ===========================================

-- 1. For every user, get last booked room_no
SELECT u.user_id, b.room_no
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id
WHERE b.booking_date = (
    SELECT MAX(booking_date)
    FROM bookings b2
    WHERE b2.user_id = u.user_id
);

-- 2. Get booking_id & total billing amount for bookings created in Nov 2021
SELECT 
    bc.booking_id,
    SUM(i.item_rate * bc.item_quantity) AS total_bill
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
WHERE MONTH(b.booking_date) = 11 AND YEAR(b.booking_date) = 2021
GROUP BY bc.booking_id;

-- 3. Get bill_id & bill amount for bills in Oct 2021 having bill amount > 1000
SELECT 
    bc.bill_id,
    SUM(i.item_rate * bc.item_quantity) AS bill_amount
FROM booking_commercials bc
JOIN items i ON i.item_id = bc.item_id
WHERE MONTH(bc.bill_date) = 10 AND YEAR(bc.bill_date) = 2021
GROUP BY bc.bill_id
HAVING bill_amount > 1000;

-- 4. Most & least ordered item each month of 2021
WITH item_summary AS (
    SELECT 
        MONTH(bill_date) AS month_no,
        item_id,
        SUM(item_quantity) AS total_qty
    FROM booking_commercials
    WHERE YEAR(bill_date) = 2021
    GROUP BY month_no, item_id
),
ranked AS (
    SELECT 
        *,
        RANK() OVER (PARTITION BY month_no ORDER BY total_qty DESC) AS rnk_max,
        RANK() OVER (PARTITION BY month_no ORDER BY total_qty ASC) AS rnk_min
    FROM item_summary
)
SELECT month_no, item_id AS most_ordered
FROM ranked WHERE rnk_max = 1
UNION ALL
SELECT month_no, item_id AS least_ordered
FROM ranked WHERE rnk_min = 1;

-- 5. Customers with second highest bill value each month of 2021
WITH bill_summary AS (
    SELECT 
        b.user_id,
        MONTH(bc.bill_date) AS month_no,
        SUM(i.item_rate * bc.item_quantity) AS bill_total
    FROM booking_commercials bc
    JOIN bookings b ON b.booking_id = bc.booking_id
    JOIN items i ON i.item_id = bc.item_id
    WHERE YEAR(bc.bill_date) = 2021
    GROUP BY b.user_id, month_no
),
ranked AS (
    SELECT *,
        DENSE_RANK() OVER (PARTITION BY month_no ORDER BY bill_total DESC) AS rnk
    FROM bill_summary
)
SELECT month_no, user_id, bill_total
FROM ranked
WHERE rnk = 2;
