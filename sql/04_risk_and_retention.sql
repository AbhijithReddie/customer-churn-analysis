-- Risk scoring and retention planning (MySQL 8.0+).
-- Uses the same rules as the Power BI report, so the numbers match the Risk Segments
-- and Retention Actions pages.

USE churn_db;


-- Q17. Customer risk view: a simple 0-7 risk score, a tier and a next best action for every customer.
-- Score: +2 month-to-month, +1 each for fiber optic, electronic check, first 12 months,
-- no tech support, no online security.
CREATE OR REPLACE VIEW vw_customer_risk AS
WITH scored AS (
    SELECT
        customer_id,
        contract,
        internet_service,
        payment_method,
        tenure,
        tenure_group,
        monthly_charges,
        tech_support,
        online_security,
        churn_flag,
        (CASE WHEN contract = 'Month-to-month' THEN 2 ELSE 0 END)
        + (CASE WHEN internet_service = 'Fiber optic' THEN 1 ELSE 0 END)
        + (CASE WHEN payment_method = 'Electronic check' THEN 1 ELSE 0 END)
        + (CASE WHEN tenure <= 12 THEN 1 ELSE 0 END)
        + (CASE WHEN tech_support = 'No' THEN 1 ELSE 0 END)
        + (CASE WHEN online_security = 'No' THEN 1 ELSE 0 END) AS risk_score
    FROM telco_churn
)
SELECT
    *,
    CASE
        WHEN risk_score >= 5 THEN 'High'
        WHEN risk_score >= 3 THEN 'Medium'
        ELSE 'Low'
    END AS risk_tier,
    CASE
        WHEN contract = 'Month-to-month' AND tenure <= 12 THEN 'Onboarding call + 1-year offer'
        WHEN payment_method = 'Electronic check' THEN 'Auto-pay switch credit'
        WHEN tech_support = 'No' OR online_security = 'No' THEN 'Free security & support trial'
        ELSE 'Loyalty reward at renewal'
    END AS recommended_action
FROM scored;


-- Q18. Does the risk tier actually separate churners from loyal customers?
SELECT
    risk_tier,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct,
    SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END) AS monthly_revenue_lost
FROM vw_customer_risk
GROUP BY risk_tier
ORDER BY churn_rate_pct DESC;


-- Q19. How does churn climb with each point of risk score?
SELECT
    risk_score,
    COUNT(*) AS total_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM vw_customer_risk
GROUP BY risk_score
ORDER BY risk_score;


-- Q20. How many active customers are high risk, and how much monthly revenue do they bring?
SELECT
    COUNT(*) AS at_risk_customers,
    SUM(monthly_charges) AS monthly_revenue_at_risk,
    SUM(monthly_charges) * 12 AS annual_revenue_at_risk,
    ROUND(AVG(tenure), 1) AS avg_tenure_months
FROM vw_customer_risk
WHERE churn_flag = 0
    AND risk_tier = 'High';


-- Q21. What should the retention team do, and for how many customers?
SELECT
    recommended_action,
    COUNT(*) AS target_customers,
    SUM(monthly_charges) AS monthly_revenue_at_risk
FROM vw_customer_risk
WHERE churn_flag = 0
    AND risk_tier = 'High'
GROUP BY recommended_action
ORDER BY target_customers DESC;


-- Q22. Retention call list: the 20 most valuable active high-risk customers.
SELECT
    ROW_NUMBER() OVER (ORDER BY monthly_charges DESC, customer_id) AS call_order,
    customer_id,
    tenure,
    contract,
    internet_service,
    payment_method,
    monthly_charges,
    risk_score,
    recommended_action
FROM vw_customer_risk
WHERE churn_flag = 0
    AND risk_tier = 'High'
ORDER BY call_order
LIMIT 20;


-- Q23. What is a retention campaign worth? Expected churners and revenue saved at 10%, 20% and 30% success.
-- Expected churners = at-risk customers x historical churn rate of the high tier (churned / total).
-- Multiplying before dividing keeps full precision in MySQL.
WITH high_tier AS (
    SELECT
        SUM(churn_flag) AS churned,
        COUNT(*) AS total
    FROM vw_customer_risk
    WHERE risk_tier = 'High'
),
at_risk AS (
    SELECT
        COUNT(*) AS customers,
        SUM(monthly_charges) AS monthly_revenue
    FROM vw_customer_risk
    WHERE churn_flag = 0
        AND risk_tier = 'High'
),
scenarios AS (
    SELECT 0.10 AS churn_reduction
    UNION ALL SELECT 0.20
    UNION ALL SELECT 0.30
)
SELECT
    CONCAT(ROUND(s.churn_reduction * 100), '%') AS churn_reduction,
    ROUND(a.customers * h.churned / h.total) AS expected_churners,
    ROUND(a.customers * h.churned * s.churn_reduction / h.total) AS customers_saved,
    ROUND(a.monthly_revenue * h.churned * s.churn_reduction / h.total) AS monthly_revenue_saved,
    ROUND(a.monthly_revenue * h.churned * s.churn_reduction * 12 / h.total) AS annual_revenue_saved
FROM scenarios AS s
CROSS JOIN at_risk AS a
CROSS JOIN high_tier AS h
ORDER BY s.churn_reduction;


-- Q24. Pareto check: how few segments explain most of the lost revenue?
WITH segment_loss AS (
    SELECT
        contract,
        internet_service,
        payment_method,
        SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END) AS monthly_revenue_lost
    FROM telco_churn
    GROUP BY contract, internet_service, payment_method
)
SELECT
    contract,
    internet_service,
    payment_method,
    monthly_revenue_lost,
    ROUND(monthly_revenue_lost * 100 / SUM(monthly_revenue_lost) OVER (), 1) AS share_pct,
    ROUND(SUM(monthly_revenue_lost) OVER (ORDER BY monthly_revenue_lost DESC
              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
          * 100 / SUM(monthly_revenue_lost) OVER (), 1) AS cumulative_share_pct
FROM segment_loss
ORDER BY monthly_revenue_lost DESC
LIMIT 8;


-- Q25. Do higher bills mean higher churn? (customers split into four equal groups by monthly charge)
WITH charge_quartiles AS (
    SELECT
        customer_id,
        monthly_charges,
        churn_flag,
        NTILE(4) OVER (ORDER BY monthly_charges, customer_id) AS charge_quartile
    FROM telco_churn
)
SELECT
    charge_quartile,
    MIN(monthly_charges) AS min_charge,
    MAX(monthly_charges) AS max_charge,
    COUNT(*) AS total_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM charge_quartiles
GROUP BY charge_quartile
ORDER BY charge_quartile;
