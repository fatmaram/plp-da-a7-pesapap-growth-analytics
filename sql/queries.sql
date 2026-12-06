-- Validation. How many transactions and users have activity before signup?
SELECT COUNT(*) AS transaction_count,
       SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS invalid_transactions,
       COUNT(DISTINCT CASE WHEN t.txn_date < u.signup_date THEN t.user_id END) AS affected_users,
       SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END) AS invalid_value
FROM transactions AS t
JOIN users AS u USING (user_id);

-- a. What are the scope and value of post-signup transaction activity?
SELECT COUNT(*) AS transactions, COUNT(DISTINCT user_id) AS transacting_users,
       SUM(amount) AS total_value, AVG(amount) AS average_value
FROM valid_transactions;

-- b. How many users signed up each month?
SELECT strftime('%Y-%m', signup_date) AS month, COUNT(*) AS signups
FROM users
GROUP BY month
ORDER BY month;

-- c. Which products lead by transaction value?
SELECT product, COUNT(*) AS transactions, SUM(amount) AS total_value,
       AVG(amount) AS average_value
FROM valid_transactions
GROUP BY product
ORDER BY total_value DESC, product;

-- d. How does post-signup activity vary by county?
SELECT u.county, COUNT(DISTINCT u.user_id) AS registered_users,
       COUNT(DISTINCT t.user_id) AS transacting_users,
       COUNT(t.txn_id) AS transactions, COALESCE(SUM(t.amount), 0) AS total_value
FROM users AS u
LEFT JOIN valid_transactions AS t USING (user_id)
GROUP BY u.county
ORDER BY total_value DESC, u.county;

-- e. Which acquisition channels drive signups and transaction activation?
SELECT u.acquisition_channel, COUNT(DISTINCT u.user_id) AS signups,
       COUNT(DISTINCT t.user_id) AS activated_users,
       100.0 * COUNT(DISTINCT t.user_id) / COUNT(DISTINCT u.user_id) AS activation_pct
FROM users AS u
LEFT JOIN valid_transactions AS t USING (user_id)
GROUP BY u.acquisition_channel
ORDER BY activation_pct DESC, u.acquisition_channel;

-- f. How do conversion counts and rates differ by experiment arm?
SELECT "group" AS arm, COUNT(*) AS assigned, SUM(converted) AS conversions,
       100.0 * AVG(converted) AS conversion_pct
FROM experiment
GROUP BY "group"
ORDER BY arm;

-- g. How did transaction value change month over month, and which periods are partial?
WITH monthly AS (
    SELECT strftime('%Y-%m', txn_date) AS month, SUM(amount) AS total_value
    FROM valid_transactions
    GROUP BY month
), compared AS (
    SELECT *, LAG(total_value) OVER (ORDER BY month) AS previous_value
    FROM monthly
)
SELECT month, total_value, previous_value, total_value - previous_value AS value_change,
       CASE WHEN previous_value > 0 THEN 100.0 * (total_value - previous_value) / previous_value END AS growth_pct,
       CASE WHEN month IN ('2026-01', '2026-06') THEN 'Partial' ELSE 'Full' END AS coverage
FROM compared
ORDER BY month;

-- h. Which transaction size bands changed in volume compared with the previous month?
WITH bands (size_band) AS (
    VALUES ('Small'), ('Medium'), ('Large')
), months AS (
    SELECT DISTINCT strftime('%Y-%m', txn_date) AS month FROM valid_transactions
), labeled AS (
    SELECT strftime('%Y-%m', txn_date) AS month,
           CASE WHEN amount >= 2000 THEN 'Large'
                WHEN amount >= 500 THEN 'Medium' ELSE 'Small' END AS size_band
    FROM valid_transactions
), counts AS (
    SELECT m.month, b.size_band, COUNT(l.size_band) AS transactions
    FROM months AS m CROSS JOIN bands AS b
    LEFT JOIN labeled AS l ON l.month = m.month AND l.size_band = b.size_band
    GROUP BY m.month, b.size_band
), compared AS (
    SELECT *, LAG(transactions) OVER (PARTITION BY size_band ORDER BY month) AS previous_count
    FROM counts
)
SELECT month, size_band, transactions, previous_count,
       transactions - previous_count AS change_in_count
FROM compared
ORDER BY month, size_band;
