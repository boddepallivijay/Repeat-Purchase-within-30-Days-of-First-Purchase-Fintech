-- Repeat within 30 days after FIRST purchase (overall)
WITH firsts AS (
  SELECT customer_id, MIN(txn_date) AS first_date
  FROM transactions WHERE status='completed'
  GROUP BY customer_id
),
repeat30 AS (
  SELECT f.customer_id, MIN(t.txn_date) AS second_date
  FROM firsts f
  JOIN transactions t
    ON t.customer_id = f.customer_id
   AND DATE(t.txn_date) > DATE(f.first_date)
   AND DATE(t.txn_date) <= DATE(f.first_date, '+30 day')
   AND t.status='completed'
  GROUP BY f.customer_id
)
SELECT ROUND(100.0 * COUNT(second_date) / COUNT(*), 2) AS repeat30_pct
FROM firsts;

-- Daily cohort Repeat-30 rate
WITH firsts AS (
  SELECT customer_id, MIN(txn_date) AS first_date
  FROM transactions WHERE status='completed'
  GROUP BY customer_id
),
cohort AS (
  SELECT DATE(first_date) AS cohort_day, COUNT(*) AS customers
  FROM firsts GROUP BY DATE(first_date)
),
repeaters AS (
  SELECT DATE(f.first_date) AS cohort_day, COUNT(DISTINCT f.customer_id) AS repeaters
  FROM firsts f
  JOIN transactions t
    ON t.customer_id = f.customer_id
   AND DATE(t.txn_date) > DATE(f.first_date)
   AND DATE(t.txn_date) <= DATE(f.first_date, '+30 day')
   AND t.status='completed'
  GROUP BY DATE(f.first_date)
)
SELECT c.cohort_day, c.customers,
       COALESCE(r.repeaters,0) AS repeaters,
       ROUND(100.0 * COALESCE(r.repeaters,0) / c.customers, 2) AS repeat30_pct
FROM cohort c
LEFT JOIN repeaters r USING (cohort_day)
ORDER BY c.cohort_day;

-- Days-to-repeat distribution
WITH firsts AS (
  SELECT customer_id, MIN(txn_date) AS first_date
  FROM transactions WHERE status='completed'
  GROUP BY customer_id
),
seconds AS (
  SELECT f.customer_id, MIN(t.txn_date) AS second_date
  FROM firsts f
  JOIN transactions t
    ON t.customer_id = f.customer_id
   AND DATE(t.txn_date) > DATE(f.first_date)
   AND t.status='completed'
  GROUP BY f.customer_id
)
SELECT CAST(julianday(second_date) - julianday(first_date) AS INT) AS days_to_repeat,
       COUNT(*) AS customers
FROM firsts f
JOIN seconds s ON s.customer_id = f.customer_id
WHERE days_to_repeat BETWEEN 1 AND 60
GROUP BY days_to_repeat
ORDER BY days_to_repeat;

-- AOV first vs repeat
WITH ranked AS (
  SELECT t.*, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY DATE(txn_date), txn_id) AS rn
  FROM transactions t WHERE t.status='completed'
)
SELECT CASE WHEN rn=1 THEN 'first' ELSE 'repeat' END AS txn_kind,
       ROUND(AVG(amount),2) AS aov
FROM ranked
GROUP BY txn_kind
ORDER BY txn_kind;

-- Premium vs Standard repeat-30
WITH firsts AS (
  SELECT t.customer_id, MIN(t.txn_date) AS first_date
  FROM transactions t WHERE t.status='completed'
  GROUP BY t.customer_id
),
repeaters AS (
  SELECT f.customer_id
  FROM firsts f
  JOIN transactions t
    ON t.customer_id = f.customer_id
   AND DATE(t.txn_date) > DATE(f.first_date)
   AND DATE(t.txn_date) <= DATE(f.first_date, '+30 day')
   AND t.status='completed'
  GROUP BY f.customer_id
)
SELECT CASE WHEN c.is_premium=1 THEN 'Premium' ELSE 'Standard' END AS segment,
       COUNT(*) AS customers,
       SUM(CASE WHEN r.customer_id IS NOT NULL THEN 1 ELSE 0 END) AS repeaters,
       ROUND(100.0 * SUM(CASE WHEN r.customer_id IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 2) AS repeat30_pct
FROM firsts f
JOIN customers c ON c.customer_id = f.customer_id
LEFT JOIN repeaters r ON r.customer_id = f.customer_id
GROUP BY segment
ORDER BY segment;
