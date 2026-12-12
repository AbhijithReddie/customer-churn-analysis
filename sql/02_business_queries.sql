-- Business questions on the telco_churn table (MySQL 8.0+).
-- churn_flag is 1 for churned and 0 for retained, so AVG(churn_flag) is the churn rate.

USE churn_db;


-- Q1. What share of our customers have churned?
SELECT
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn;


-- Q2. Which contract types lose the most customers?
SELECT
    contract,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn
GROUP BY contract
ORDER BY churn_rate_pct DESC;


-- Q3. Do new customers churn more than long-term customers?
SELECT
    tenure_group,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn
GROUP BY tenure_group
ORDER BY tenure_group;


-- Q4. Which internet service has the highest churn?
SELECT
    internet_service,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn
GROUP BY internet_service
ORDER BY churn_rate_pct DESC;


-- Q5. Which payment methods are linked to higher churn?
SELECT
    payment_method,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn
GROUP BY payment_method
ORDER BY churn_rate_pct DESC;


-- Q6a. Do customers without tech support churn more?
SELECT
    tech_support,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn
GROUP BY tech_support
ORDER BY churn_rate_pct DESC;


-- Q6b. Do customers without online security churn more?
SELECT
    online_security,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn
GROUP BY online_security
ORDER BY churn_rate_pct DESC;


-- Q7. How much monthly revenue are we losing to churn?
SELECT
    SUM(monthly_charges) AS total_monthly_revenue,
    SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END) AS monthly_revenue_lost,
    ROUND(SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END) * 100 / SUM(monthly_charges), 2) AS revenue_lost_pct,
    SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END) * 12 AS annual_revenue_lost
FROM telco_churn;


-- Q8. How do churned customers differ from retained customers on tenure and charges?
SELECT
    churn,
    COUNT(*) AS total_customers,
    ROUND(AVG(tenure), 1) AS avg_tenure_months,
    ROUND(AVG(monthly_charges), 2) AS avg_monthly_charges,
    ROUND(AVG(total_charges), 2) AS avg_total_charges
FROM telco_churn
GROUP BY churn;


-- Q9. Which customer segment (contract + internet + payment) has the highest churn risk?
-- Only segments with at least 100 customers, so small groups do not distort the ranking.
SELECT
    contract,
    internet_service,
    payment_method,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct,
    SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END) AS monthly_revenue_lost
FROM telco_churn
GROUP BY contract, internet_service, payment_method
HAVING COUNT(*) >= 100
ORDER BY churn_rate_pct DESC
LIMIT 10;


-- Q10. Do senior citizens churn more than other customers?
SELECT
    senior_citizen,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn
GROUP BY senior_citizen
ORDER BY churn_rate_pct DESC;
