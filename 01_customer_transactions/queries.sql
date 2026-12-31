CREATE database Customers_transactions;
UPDATE Customers SET Gender = NULL WHERE Gender = '';
UPDATE Customers SET Age = NULL WHERE Age = '';
ALTER TABLE Customers MODIFY Age INT NULL;

CREATE TABLE Transactions(
	date_new DATE,
    Id_check INT,
    ID_client int,
    Count_products DECIMAL(10, 3),
    Sum_payment DECIMAL(10, 2)
);

LOAD DATA INFILE "C:\\ProgramData\\MySQL\\MySQL Server 9.7\\Uploads\\TRANSACTIONS.csv"
INTO TABLE Transactions
FIELDS TERMINATED BY ';'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SHOW VARIABLES LIKE 'secure_file_priv';

# Cписок клиентов с непрерывной историей за год, то есть каждый месяц на регулярной основе без пропусков за указанный годовой период, средний чек за период с 01.06.2015 по 01.06.2016, средняя сумма покупок за месяц, количество всех операций по клиенту за период;
# В данных 13 календарных месяцев: с июня 2015 по июнь 2016 включительно
SELECT Id_client AS 'ID клиента', 
		SUM(Sum_payment)/COUNT(DISTINCT Id_check) as 'Средний чек', 
        SUM(Sum_payment)/13 AS 'Cредняя сумма покупок за месяц',
        COUNT(*) AS 'Кол-во операций'
FROM transactions
GROUP BY Id_client
HAVING COUNT(DISTINCT YEAR(date_new) * 100 + MONTH(date_new)) = 13
ORDER BY COUNT(*) DESC;

# Информацию в разрезе месяцев: средняя сумма чека в месяц; среднее количество операций в месяц; среднее количество клиентов, которые совершали операции; долю от общего количества операций за год и долю в месяц от общей суммы операций; вывести % соотношение M/F/NA в каждом месяце с их долей затрат;
WITH full_period AS (
    SELECT 
        COUNT(*) AS count_payments,
        SUM(Sum_payment) AS sum_payments
    FROM transactions
),
monthly_base AS (
    SELECT 
        YEAR(t.date_new) * 100 + MONTH(t.date_new) AS Date_id,
        CONCAT(YEAR(t.date_new), ', ', MONTHNAME(t.date_new)) AS Yearmonth,
        t.Id_client,
        t.Id_check,
        t.Sum_payment,
        COALESCE(c.Gender, 'NA') AS gender_group
    FROM transactions t
    JOIN customers c
        ON c.Id_client = t.Id_client
)
SELECT 
    Date_id,
    Yearmonth AS 'Год, месяц',
    ROUND(SUM(Sum_payment) / COUNT(DISTINCT Id_check), 2) AS 'Средняя сумма чека',
    COUNT(*) AS 'Кол-во операций в месяц',
    COUNT(*) / COUNT(DISTINCT Id_client) AS 'Среднее кол-во операций (на клиента) в месяц',
    COUNT(DISTINCT Id_client) AS 'Кол-во клиентов, которые совершали операции',
    ROUND(COUNT(*) / (SELECT count_payments FROM full_period) * 100, 2) AS 'Доля от общего кол-ва операций за год, %',
    ROUND(SUM(Sum_payment) / (SELECT sum_payments FROM full_period) * 100, 2) AS 'Доля от общей суммы операций за год, %',

    -- Объединённый столбец: % соотношение M / F / NA по уникальным клиентам
    CONCAT(
        'M: ', ROUND(COUNT(DISTINCT CASE WHEN gender_group = 'M' THEN Id_client END) * 100 / COUNT(DISTINCT Id_client), 2), '% / ',
        'F: ', ROUND(COUNT(DISTINCT CASE WHEN gender_group = 'F' THEN Id_client END) * 100 / COUNT(DISTINCT Id_client), 2), '% / ',
        'NA: ', ROUND(COUNT(DISTINCT CASE WHEN gender_group = 'NA' THEN Id_client END) * 100 / COUNT(DISTINCT Id_client), 2), '%'
    ) AS 'Соотношение полов',

    -- Объединённый столбец: доля затрат M / F / NA в месяце
    CONCAT(
        'M: ', ROUND(COALESCE(SUM(CASE WHEN gender_group = 'M' THEN Sum_payment END), 0) * 100 / SUM(Sum_payment), 2), '% / ',
        'F: ', ROUND(COALESCE(SUM(CASE WHEN gender_group = 'F' THEN Sum_payment END), 0) * 100 / SUM(Sum_payment), 2), '% / ',
        'NA: ', ROUND(COALESCE(SUM(CASE WHEN gender_group = 'NA' THEN Sum_payment END), 0) * 100 / SUM(Sum_payment), 2), '%'
    ) AS 'Доля затрат по полу'
FROM monthly_base
GROUP BY Date_id, Yearmonth
ORDER BY Date_id;

# возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %
WITH base_tx AS (
    SELECT 
        t.Id_client,
        t.Id_check,
        t.date_new,
        t.Sum_payment,
        YEAR(t.date_new) AS yr,
        QUARTER(t.date_new) AS qtr,
        CONCAT(YEAR(t.date_new), ', Q', QUARTER(t.date_new)) AS year_quarter,
        CASE 
            WHEN c.Age IS NULL THEN 'NA'
            WHEN c.Age < 0 THEN 'NA'
            WHEN c.Age >= 70 THEN '70+'
            ELSE CONCAT(FLOOR(c.Age / 10) * 10, '-', FLOOR(c.Age / 10) * 10 + 9)
        END AS age_group
    FROM transactions t
    LEFT JOIN customers c
        ON c.Id_client = t.Id_client
),
total_period AS (
    SELECT 
        age_group,
        SUM(Sum_payment) AS total_sum_all_period,
        COUNT(*) AS total_cnt_all_period
    FROM base_tx
    GROUP BY age_group
),
quarterly_group AS (
    SELECT 
        yr,
        qtr,
        year_quarter,
        age_group,
        SUM(Sum_payment) AS qtr_sum,
        COUNT(*) AS qtr_cnt,
        COUNT(DISTINCT Id_client) AS qtr_clients,
        SUM(Sum_payment) / COUNT(DISTINCT Id_check) AS avg_check_qtr
    FROM base_tx
    GROUP BY yr, qtr, year_quarter, age_group
),
quarterly_totals AS (
    SELECT 
        yr,
        qtr,
        SUM(qtr_sum) AS all_groups_qtr_sum,
        SUM(qtr_cnt) AS all_groups_qtr_cnt
    FROM quarterly_group
    GROUP BY yr, qtr
)
SELECT 
    qg.year_quarter AS 'Год, квартал',
    qg.age_group AS 'Возрастная группа',

    tp.total_sum_all_period AS 'Сумма операций (весь период)',
    tp.total_cnt_all_period AS 'Кол-во операций (весь период)',

    ROUND(qg.avg_check_qtr, 2) AS 'Средний чек (квартал)',
    ROUND(qg.qtr_sum / NULLIF(qg.qtr_clients, 0), 2) AS 'Средняя сумма на клиента (квартал)',
    ROUND(qg.qtr_cnt / NULLIF(qg.qtr_clients, 0), 2) AS 'Среднее кол-во операций на клиента (квартал)',

    ROUND(qg.qtr_sum * 100.0 / NULLIF(qt.all_groups_qtr_sum, 0), 2) AS 'Доля суммы в квартале, %',
    ROUND(qg.qtr_cnt * 100.0 / NULLIF(qt.all_groups_qtr_cnt, 0), 2) AS 'Доля кол-ва операций в квартале, %'
FROM quarterly_group qg
JOIN quarterly_totals qt
    ON qt.yr = qg.yr
   AND qt.qtr = qg.qtr
JOIN total_period tp
    ON tp.age_group = qg.age_group
ORDER BY qg.yr, qg.qtr, qg.age_group;