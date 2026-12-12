-- Advanced analysis on the telco_churn table: revenue share, rankings, add-on services,
-- contract x tenure, customers still at risk, and a reusable view for reporting (MySQL 8.0+).

USE churn_db;


-- Q11. What share of lost revenue comes from each contract type?
SELECT
    contract,
    SUM(monthly_charges) AS monthly_revenue_lost,
    ROUND(SUM(monthly_charges) * 100 / SUM(SUM(monthly_charges)) OVER (), 2) AS share_of_lost_revenue_pct
FROM telco_churn
WHERE churn_flag = 1
GROUP BY contract
ORDER BY monthly_revenue_lost DESC;


-- Q12. Which segments cost us the most revenue? (ranked by monthly revenue lost)
WITH segment_loss AS (
    SELECT
        contract,
        internet_service,
        payment_method,
        COUNT(*) AS total_customers,
        ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct,
        SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END) AS monthly_revenue_lost
    FROM telco_churn
    GROUP BY contract, internet_service, payment_method
)
SELECT
    RANK() OVER (ORDER BY monthly_revenue_lost DESC) AS revenue_loss_rank,
    contract,
    internet_service,
    payment_method,
    total_customers,
    churn_rate_pct,
    monthly_revenue_lost
FROM segment_loss
ORDER BY revenue_loss_rank
LIMIT 10;


-- Q13. Do customers with more add-on services (security, backup, protection, support) churn less?
WITH addon_counts AS (
    SELECT
        churn_flag,
        (CASE WHEN online_security = 'Yes' THEN 1 ELSE 0 END)
        + (CASE WHEN online_backup = 'Yes' THEN 1 ELSE 0 END)
        + (CASE WHEN device_protection = 'Yes' THEN 1 ELSE 0 END)
        + (CASE WHEN tech_support = 'Yes' THEN 1 ELSE 0 END) AS addon_count
    FROM telco_churn
    WHERE internet_service <> 'No'
)
SELECT
    addon_count,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM addon_counts
GROUP BY addon_count
ORDER BY addon_count;


-- Q14. Are new month-to-month customers the worst combination? (contract x tenure group)
SELECT
    contract,
    tenure_group,
    COUNT(*) AS total_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct
FROM telco_churn
GROUP BY contract, tenure_group
ORDER BY contract, tenure_group;


-- Q15. How many active customers are still in the top-loss segment (M2M + Fiber + E-check), and how much revenue do they bring?
SELECT
    COUNT(*) AS active_segment_customers,
    SUM(monthly_charges) AS monthly_revenue_at_risk,
    ROUND(AVG(tenure), 1) AS avg_tenure_months
FROM telco_churn
WHERE churn_flag = 0
    AND contract = 'Month-to-month'
    AND internet_service = 'Fiber optic'
    AND payment_method = 'Electronic check';


-- Q16. Reusable view: one row per segment with churn KPIs (handy for Power BI or ad-hoc queries).
CREATE OR REPLACE VIEW vw_segment_summary AS
SELECT
    contract,
    internet_service,
    payment_method,
    COUNT(*) AS total_customers,
    SUM(churn_flag) AS churned_customers,
    ROUND(AVG(churn_flag) * 100, 2) AS churn_rate_pct,
    SUM(CASE WHEN churn_flag = 1 THEN monthly_charges ELSE 0 END) AS monthly_revenue_lost
FROM telco_churn
GROUP BY contract, internet_service, payment_method;

-- Example: top 5 segments by churn rate with at least 100 customers
SELECT *
FROM vw_segment_summary
WHERE total_customers >= 100
ORDER BY churn_rate_pct DESC
LIMIT 5;
