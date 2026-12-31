
CREATE DATABASE spotify_db;
USE spotify_db;
DROP TABLE IF EXISTS users;
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    name VARCHAR(50),
    registration_date DATE
);

DROP TABLE IF EXISTS subscriptions;
CREATE TABLE subscriptions (
    subscription_id INT PRIMARY KEY,
    user_id INT,
    plan_type VARCHAR(50),
    price INT,
    start_date DATE,
    end_date DATE
);

DROP TABLE IF EXISTS payments;
CREATE TABLE payments (
    payment_id INT PRIMARY KEY,
    user_id INT,
    amount INT,
    payment_date DATE
);
INSERT INTO users (user_id, name, registration_date) VALUES
(1, 'Aliya', '2023-01-01 00:00:00'),
(2, 'Timur', '2023-01-08 00:00:00'),
(3, 'Dana', '2023-01-15 00:00:00'),
(4, 'Askar', '2023-01-22 00:00:00'),
(5, 'Zarina', '2023-01-29 00:00:00'),
(6, 'Miras', '2023-02-05 00:00:00'),
(7, 'Aruzhan', '2023-02-12 00:00:00'),
(8, 'Nursultan', '2023-02-19 00:00:00'),
(9, 'Kamila', '2023-02-26 00:00:00'),
(10, 'Yerlan', '2023-03-05 00:00:00'),
(11, 'Amina', '2023-03-12 00:00:00'),
(12, 'Dias', '2023-03-19 00:00:00'),
(13, 'Saltanat', '2023-03-26 00:00:00'),
(14, 'Bekzat', '2023-04-02 00:00:00'),
(15, 'Madina', '2023-04-09 00:00:00'),
(16, 'Alisher', '2023-04-16 00:00:00'),
(17, 'Anel', '2023-04-23 00:00:00'),
(18, 'Samat', '2023-04-30 00:00:00'),
(19, 'Ayaulym', '2023-05-07 00:00:00'),
(20, 'Adil', '2023-05-14 00:00:00');
INSERT INTO subscriptions (subscription_id, user_id, plan_type, price, start_date, end_date) VALUES
(1, 1, 'Premium', 1500, '2023-02-15', '2023-03-16'),
(2, 1, 'Premium', 1500, '2023-03-17', '2023-04-15'),
(3, 2, 'Premium', 1500, '2023-01-22', '2023-02-20'),
(4, 3, 'Premium', 1500, '2023-03-13', '2023-04-11'),
(5, 3, 'Premium', 1500, '2023-04-12', '2023-05-11'),
(6, 3, 'Premium', 1500, '2023-05-12', '2023-06-10'),
(7, 4, 'Premium', 1500, '2023-02-26', '2023-03-27'),
(8, 5, 'Premium', 1500, '2023-01-02', '2023-01-31'),
(9, 6, 'Premium', 1500, '2023-02-10', '2023-03-11'),
(10, 7, 'Premium', 1500, '2023-02-15', '2023-03-16'),
(11, 8, 'Premium', 1500, '2023-03-25', '2023-04-23'),
(12, 8, 'Premium', 1500, '2023-04-24', '2023-05-23'),
(13, 8, 'Premium', 1500, '2023-05-24', '2023-06-22'),
(14, 9, 'Premium', 1500, '2023-03-11', '2023-04-09'),
(15, 9, 'Premium', 1500, '2023-04-10', '2023-05-09'),
(16, 9, 'Premium', 1500, '2023-05-10', '2023-06-08'),
(17, 10, 'Premium', 1500, '2023-03-04', '2023-04-02'),
(18, 10, 'Premium', 1500, '2023-04-03', '2023-05-02'),
(19, 10, 'Premium', 1500, '2023-05-03', '2023-06-01'),
(20, 11, 'Premium', 1500, '2023-02-08', '2023-03-09');
INSERT INTO payments (payment_id, user_id, payment_date, amount) VALUES
(1, 1, '2023-02-15', 1500),
(2, 1, '2023-03-17', 1000),
(3, 2, '2023-01-22', 3000),
(4, 3, '2023-03-13', 2500),
(5, 3, '2023-04-12', 2000),
(6, 3, '2023-05-12', 1000),
(7, 4, '2023-02-26', 1500),
(8, 5, '2023-01-02', 1500),
(9, 6, '2023-02-10', 2000),
(10, 7, '2023-02-15', 3000),
(11, 8, '2023-03-25', 2500),
(12, 8, '2023-04-24', 1000),
(13, 8, '2023-05-24', 2000),
(14, 9, '2023-03-11', 2500),
(15, 9, '2023-04-10', 2500),
(16, 9, '2023-05-10', 2500),
(17, 10, '2023-03-04', 2000),
(18, 10, '2023-04-03', 3000),
(19, 10, '2023-05-03', 3000),
(20, 11, '2023-02-08', 3000);

CREATE TEMPORARY TABLE temp_events AS
SELECT
    user_id,
    registration_date AS event_date
FROM users
UNION ALL
SELECT
    user_id,
    start_date AS event_date
FROM subscriptions
UNION ALL
SELECT
    user_id,
    payment_date AS event_date
FROM payments;

#1. Напишите SQL-запрос, который покажет количество DAU (уникальных пользователей в день).

SELECT
    event_date,
    COUNT(DISTINCT user_id) AS DAU
FROM temp_events
GROUP BY event_date
ORDER BY event_date;

#2. Сгруппируйте пользователей по неделям и рассчитай WAU.

SELECT
    WEEK(event_date) AS week,
    COUNT(DISTINCT user_id) AS WAU
FROM temp_events
GROUP BY WEEK(event_date)
ORDER BY week;

#3. Сделайте аналогичный запрос для MAU.

SELECT
    MONTH(event_date) AS month,
    COUNT(DISTINCT user_id) AS MAU
FROM temp_events
GROUP BY MONTH(event_date)
ORDER BY month;

#4. Найдите процент удержанных пользователей (Retention Rate).
DROP TEMPORARY TABLE IF EXISTS temp_events_copy;

CREATE TEMPORARY TABLE temp_events_copy AS
SELECT *
FROM temp_events;

WITH monthly_users AS (
    SELECT DISTINCT
        MONTH(event_date) AS month,
        LAST_DAY(event_date) AS month_last_day,
        user_id
    FROM temp_events
),
max_date AS (
    SELECT
        user_id,
        MAX(event_date) AS max_date
    FROM temp_events_copy
    GROUP BY user_id
)
SELECT
    m.month,
    SUM(
        CASE
            WHEN d.max_date > month_last_day
            THEN 1.0
            ELSE 0
        END
    ) / COUNT(*) * 100.0 AS retention_rate,

    SUM(
        CASE
            WHEN d.max_date > month_last_day
            THEN 1
            ELSE 0
        END
    ) AS retained_users,

    COUNT(*) AS total_users

FROM monthly_users m
JOIN max_date d
    ON m.user_id = d.user_id

GROUP BY m.month
ORDER BY m.month;

#5. Найдите процент потерянных пользователей (Churn Rate).

WITH monthly_users AS (
    SELECT DISTINCT
        MONTH(event_date) AS month,
        LAST_DAY(event_date) AS month_last_day,
        user_id
    FROM temp_events
),
max_date AS (
    SELECT
        user_id,
        MAX(event_date) AS max_date
    FROM temp_events_copy
    GROUP BY user_id
)
SELECT
    m.month,
    SUM(
        CASE
            WHEN d.max_date <= month_last_day
            THEN 1.0
            ELSE 0
        END
    ) / COUNT(*) * 100.0 AS churn_rate,

    SUM(
        CASE
            WHEN d.max_date <= month_last_day
            THEN 1
            ELSE 0
        END
    ) AS churned_users,

    COUNT(*) AS total_users

FROM monthly_users m
JOIN max_date d
    ON m.user_id = d.user_id

GROUP BY m.month
ORDER BY m.month;