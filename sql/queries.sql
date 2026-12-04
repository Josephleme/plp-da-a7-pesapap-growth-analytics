-- VALIDATION QUERY: Identify transactions occurring before signup date

SELECT 
    COUNT(t.txn_id) AS invalid_txn_count,
    ROUND(COUNT(t.txn_id) * 100.0 / (SELECT COUNT(*) FROM transactions), 2) AS invalid_txn_percentage
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date < u.signup_date;

-- QUESTION a: Total transaction volume and revenue by product type

SELECT 
    product,
    COUNT(txn_id) AS total_transactions,
    SUM(amount) AS total_revenue,
    ROUND(AVG(amount), 2) AS average_order_value
FROM transactions
GROUP BY product
ORDER BY total_revenue DESC;

-- QUESTION b: Top 3 counties by active users count

SELECT 
    u.county,
    COUNT(DISTINCT t.user_id) AS active_user_count
FROM users u
JOIN transactions t ON u.user_id = t.user_id
GROUP BY u.county
ORDER BY active_user_count DESC
LIMIT 3;

-- QUESTION c: Monthly acquisition trend by channel

SELECT 
    STRFTIME('%Y-%m', signup_date) AS acquisition_month,
    acquisition_channel,
    COUNT(user_id) AS new_users
FROM users
GROUP BY acquisition_month, acquisition_channel
ORDER BY acquisition_month ASC, new_users DESC;

-- QUESTION d: Average transaction size for users acquired via 'Referral'

SELECT 
    ROUND(AVG(t.amount), 2) AS avg_referral_transaction_amount
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE u.acquisition_channel = 'Referral';

-- QUESTION e: Identification of high-value churn risks
-- Users who spent > 50,000 Kes whose last transaction was > 60 days ago

SELECT 
    user_id,
    total_spent,
    days_since_last_txn
FROM (
    SELECT 
        user_id,
        SUM(amount) AS total_spent,
        JULIANDAY('2026-06-15') - JULIANDAY(MAX(txn_date)) AS days_since_last_txn
    FROM transactions
    GROUP BY user_id
)
WHERE total_spent > 50000 AND days_since_last_txn > 60
ORDER BY total_spent DESC;

-- QUESTION f: Penetration rate of product types across counties

SELECT 
    u.county,
    t.product,
    COUNT(t.txn_id) AS product_txn_count,
    ROUND(COUNT(t.txn_id) * 100.0 / SUM(COUNT(t.txn_id)) OVER(PARTITION BY u.county), 2) AS county_volume_percentage
FROM users u
JOIN transactions t ON u.user_id = t.user_id
GROUP BY u.county, t.product
ORDER BY u.county, county_volume_percentage DESC;

-- QUESTION g: User sequential transaction delta using LAG and CTE

WITH OrderedTxns AS (
    SELECT 
        user_id,
        txn_date,
        amount,
        LAG(amount, 1) OVER (PARTITION BY user_id ORDER BY txn_date ASC, txn_id ASC) AS prev_amount
    FROM transactions
)
SELECT 
    user_id,
    txn_date,
    amount,
    prev_amount,
    CASE 
        WHEN prev_amount IS NULL THEN 'First Transaction'
        ELSE CAST((amount - prev_amount) AS TEXT)
    END AS amount_delta
FROM OrderedTxns
LIMIT 100;

-- QUESTION h: Rolling MoM Revenue growth rate using CTE, LAG, and CASE

WITH MonthlyRev AS (
    SELECT 
        STRFTIME('%Y-%m', txn_date) AS txn_month,
        SUM(amount) AS current_month_revenue
    FROM transactions
    GROUP BY txn_month
),
MoM_Growth AS (
    SELECT 
        txn_month,
        current_month_revenue,
        LAG(current_month_revenue, 1) OVER (ORDER BY txn_month ASC) AS previous_month_revenue
    FROM MonthlyRev
)
SELECT 
    txn_month,
    current_month_revenue,
    COALESCE(previous_month_revenue, 0) AS previous_month_revenue,
    CASE 
        WHEN previous_month_revenue IS NULL THEN '0.00% (Baseline)'
        ELSE ROUND(((current_month_revenue - previous_month_revenue) * 100.0 / previous_month_revenue), 2) || '%'
    END AS revenue_growth_rate
FROM MoM_Growth;
