CREATE TABLE telco_customers (
 customer_id VARCHAR(20) PRIMARY KEY,
 gender VARCHAR(10),
 senior_citizen INTEGER,
 partner VARCHAR(5),
 dependents VARCHAR(5),
 tenure INTEGER,
 phone_service VARCHAR(5),
 multiple_lines VARCHAR(30),
 internet_service VARCHAR(30),
 online_security VARCHAR(30),
 online_backup VARCHAR(30),
 device_protection VARCHAR(30),
 tech_support VARCHAR(30),
 streaming_tv VARCHAR(30),
 streaming_movies VARCHAR(30),
 contract VARCHAR(30),
 paperless_billing VARCHAR(5),
 payment_method VARCHAR(40),
 monthly_charges NUMERIC(10,2),
 total_charges NUMERIC(10,2),
 churn VARCHAR(5)
);

-- Verify import and data quality
SELECT COUNT(*) AS total_rows FROM telco_customers;

SELECT * FROM telco_customers LIMIT 10;

SELECT
 COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_ids,
 COUNT(*) - COUNT(DISTINCT customer_id) AS duplicate_ids,
 COUNT(*) FILTER (WHERE churn IS NULL) AS missing_churn
FROM telco_customers;

SELECT churn, COUNT(*) AS customers
FROM telco_customers
GROUP BY churn;

--Overall churn baseline
SELECT
 COUNT(*) AS total_customers,
 COUNT(*) FILTER (WHERE churn = 'Yes') AS churned_customers,
 ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes')
       / NULLIF(COUNT(*), 0), 2) AS churn_rate_percent
FROM telco_customers;

-- Tenure and charges analysis
SELECT churn, COUNT(*) AS customers,
 ROUND(AVG(tenure), 1) AS avg_tenure_months,
 ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges,
 ROUND(AVG(total_charges), 2) AS avg_total_charges
FROM telco_customers
GROUP BY churn
ORDER BY churn;

SELECT contract, COUNT(*) AS customers,
 ROUND(AVG(tenure), 1) AS avg_tenure,
 ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges
FROM telco_customers
GROUP BY contract
ORDER BY avg_tenure DESC;

-- Find high-risk combinations
SELECT contract, internet_service, tech_support,
 COUNT(*) AS customers,
 ROUND(100.0 * COUNT(*) FILTER (WHERE churn = 'Yes')
       / NULLIF(COUNT(*), 0), 2) AS churn_rate_percent
FROM telco_customers
GROUP BY contract, internet_service, tech_support
HAVING COUNT(*) >= 30
ORDER BY churn_rate_percent DESC;

--CTE and window function
WITH segment_churn AS (
 SELECT contract, COUNT(*) AS customers,
        COUNT(*) FILTER (WHERE churn = 'Yes') AS churned,
        100.0 * COUNT(*) FILTER (WHERE churn = 'Yes')
          / NULLIF(COUNT(*), 0) AS churn_rate
 FROM telco_customers
 GROUP BY contract
)
SELECT contract, customers, churned,
 ROUND(churn_rate, 2) AS churn_rate_percent,
 RANK() OVER (ORDER BY churn_rate DESC) AS churn_rank
FROM segment_churn
ORDER BY churn_rank;
