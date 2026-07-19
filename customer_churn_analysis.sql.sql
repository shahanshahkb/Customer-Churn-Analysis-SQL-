-- ============================================================
-- Customer Churn Analysis - SQL Project
-- Dataset: customer_churn_dataset-testing-master.csv
-- ============================================================
CREATE TABLE customer_churn (
    customer_id       INTEGER PRIMARY KEY,
    age               INTEGER,
    gender            VARCHAR(10),
    tenure            INTEGER,
    usage_frequency   INTEGER,
    support_calls     INTEGER,
    payment_delay     INTEGER,
    subscription_type VARCHAR(20),
    contract_length   VARCHAR(20),
    total_spend       NUMERIC(10,2),
    last_interaction  INTEGER,
    churn             SMALLINT
);

select *
from customer_churn
	
-- STEP 2: Load data

COPY customer_churn(customer_id, age, gender, tenure, usage_frequency, support_calls, payment_delay, subscription_type, contract_length, total_spend, last_interaction, churn)
FROM '/Users/Excel project/customer_churn_dataset-testing-master.csv'
DELIMITER ','
CSV HEADER;


---STEP 3: Sanity check
-- ------------------------------------------------------------
SELECT COUNT(*) AS total_rows FROM customer_churn;
SELECT * FROM customer_churn LIMIT 10;
-- ==========================
-- Q&A: BASIC SQL QUESTIONS 
-- ============================================================
 
--  View all columns and rows (first 20)
SELECT * 
FROM customer_churn LIMIT 20;
 
select *
	from customer_churn limit 10



--  Count total number of customers

select  count(*) as total_customer
	from customer_churn

 
-- List all distinct subscription types
SELECT DISTINCT subscription_type 
FROM customer_churn;
 
 
-- List all distinct contract lengths
SELECT DISTINCT contract_length 
	FROM customer_churn;
 
 
-- Find all customers older than 40
SELECT customer_id, age, gender
FROM customer_churn
WHERE age > 40
LIMIT 20;
 
 
-- Find all customers who have churned (churn = 1)
SELECT customer_id, age, subscription_type, churn
FROM customer_churn
WHERE churn = 1
LIMIT 20;
 
 
-- Find all customers who have NOT churned
SELECT customer_id, age, subscription_type, churn
FROM customer_churn
WHERE churn = 0
LIMIT 20;
 
 
--  Sort customers by total_spend, highest first
SELECT customer_id, total_spend
FROM customer_churn
ORDER BY total_spend DESC
LIMIT 20;
 
 
--Find the minimum and maximum age in the dataset
SELECT MIN(age) AS youngest, MAX(age) AS oldest
FROM customer_churn;
 
 
-- Find the average total_spend across all customers
SELECT ROUND(AVG(total_spend), 2) AS avg_spend
FROM customer_churn;
 
 
--  Count how many male and how many female customers there are
SELECT gender, COUNT(*) AS total
FROM customer_churn
GROUP BY gender;
 
 
-- Find customers with more than 5 support calls
SELECT customer_id, support_calls
FROM customer_churn
WHERE support_calls > 5
LIMIT 20;
 
 
-- Find customers on a "Monthly" contract with "Premium" subscription
SELECT customer_id, contract_length, subscription_type
FROM customer_churn
WHERE contract_length = 'Monthly' AND subscription_type = 'Premium'
LIMIT 20;
 
 
-- Update example - flag customers with 0 payment delay (just a sample UPDATE, run with care)

ALTER TABLE customer_churn ADD COLUMN no_delay_flag BOOLEAN;
UPDATE customer_churn SET no_delay_flag = TRUE WHERE payment_delay = 0;
 
 
-- Delete example - remove a single test row by id (just a sample DELETE, run with care)

DELETE FROM customer_churn 
	WHERE customer_id = 99999;
 

-- ============================================================
-- Q&A: BUSINESS QUESTIONS ANSWERED WITH SQL
-- ============================================================

-- Q1: What is the overall churn rate?
SELECT
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn;


-- Q2: How many customers are there per subscription type, and what % of each has churned?
SELECT
    subscription_type,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn
GROUP BY subscription_type
ORDER BY churn_rate_percent DESC;


-- Q3: Does contract length affect churn rate?
SELECT
    contract_length,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn
GROUP BY contract_length
ORDER BY churn_rate_percent DESC;


-- Q4: Is there a difference in churn rate between genders?
SELECT
    gender,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn
GROUP BY gender;


-- Q5: What is the average tenure, spend, and support calls for churned vs retained customers?
SELECT
    churn,
    COUNT(*) AS customers,
    ROUND(AVG(tenure), 1) AS avg_tenure,
    ROUND(AVG(total_spend), 2) AS avg_total_spend,
    ROUND(AVG(support_calls), 1) AS avg_support_calls,
    ROUND(AVG(payment_delay), 1) AS avg_payment_delay
FROM customer_churn
GROUP BY churn;


-- Q6: Do customers with more support calls churn more often?
SELECT
    support_calls,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn
GROUP BY support_calls
ORDER BY support_calls;


-- Q7: Which age group churns the most?
SELECT
    CASE
        WHEN age < 25 THEN '18-24'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55+'
    END AS age_group,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn
GROUP BY age_group
ORDER BY age_group;


-- Q8: Does payment delay correlate with churn?
SELECT
    CASE
        WHEN payment_delay = 0 THEN 'No Delay'
        WHEN payment_delay BETWEEN 1 AND 10 THEN '1-10 days'
        WHEN payment_delay BETWEEN 11 AND 20 THEN '11-20 days'
        ELSE '20+ days'
    END AS delay_bucket,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn
GROUP BY delay_bucket
ORDER BY delay_bucket;


-- Q9: What is the total and average revenue (total_spend) contributed by churned customers?
SELECT
    SUM(total_spend) AS total_revenue_from_churned,
    ROUND(AVG(total_spend), 2) AS avg_spend_per_churned_customer
FROM customer_churn
WHERE churn = 1;


-- Q10: Which subscription + contract length combination has the highest churn rate?
SELECT
    subscription_type,
    contract_length,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn
GROUP BY subscription_type, contract_length
ORDER BY churn_rate_percent DESC;


-- Q11: How does "last interaction" (days since last activity) relate to churn?
SELECT
    CASE
        WHEN last_interaction <= 7 THEN '0-7 days'
        WHEN last_interaction BETWEEN 8 AND 15 THEN '8-15 days'
        WHEN last_interaction BETWEEN 16 AND 22 THEN '16-22 days'
        ELSE '22+ days'
    END AS interaction_bucket,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) AS churn_rate_percent
FROM customer_churn
GROUP BY interaction_bucket
ORDER BY interaction_bucket;


-- Q12: Top 10 highest-spending customers who churned (potential loss for the business)
SELECT
    customer_id,
    age,
    gender,
    subscription_type,
    contract_length,
    total_spend
FROM customer_churn
WHERE churn = 1
ORDER BY total_spend DESC
LIMIT 10;


-- Q13: Does usage frequency differ between churned and retained customers?
SELECT
    churn,
    ROUND(AVG(usage_frequency), 2) AS avg_usage_frequency,
    MIN(usage_frequency) AS min_usage,
    MAX(usage_frequency) AS max_usage
FROM customer_churn
GROUP BY churn;


-- Q14: Rank subscription types by average customer lifetime spend
SELECT
    subscription_type,
    ROUND(AVG(total_spend), 2) AS avg_spend,
    RANK() OVER (ORDER BY AVG(total_spend) DESC) AS spend_rank
FROM customer_churn
GROUP BY subscription_type;


-- Q15: What % of total customers each contract length represents, and its churn contribution?
SELECT
    contract_length,
    COUNT(*) AS total_customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_all_customers,
    SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100.0 * SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END)
          / SUM(SUM(CASE WHEN churn = 1 THEN 1 ELSE 0 END)) OVER (), 2) AS pct_of_all_churn
FROM customer_churn
GROUP BY contract_length;