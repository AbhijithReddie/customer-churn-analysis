-- Creates the churn database and the telco_churn table (MySQL 8.0+).
-- Run this first in MySQL Workbench, then load data/processed/telco_churn_clean.csv.

CREATE DATABASE IF NOT EXISTS churn_db;
USE churn_db;

DROP TABLE IF EXISTS telco_churn;

CREATE TABLE telco_churn (
    customer_id        VARCHAR(20) PRIMARY KEY,
    gender             VARCHAR(10),
    senior_citizen     VARCHAR(3),
    partner            VARCHAR(3),
    dependents         VARCHAR(3),
    tenure             INT,
    phone_service      VARCHAR(3),
    multiple_lines     VARCHAR(20),
    internet_service   VARCHAR(20),
    online_security    VARCHAR(20),
    online_backup      VARCHAR(20),
    device_protection  VARCHAR(20),
    tech_support       VARCHAR(20),
    streaming_tv       VARCHAR(20),
    streaming_movies   VARCHAR(20),
    contract           VARCHAR(20),
    paperless_billing  VARCHAR(3),
    payment_method     VARCHAR(30),
    monthly_charges    DECIMAL(8, 2),
    total_charges      DECIMAL(10, 2),
    churn              VARCHAR(3),
    tenure_group       VARCHAR(10),
    churn_flag         TINYINT,
    CHECK (churn_flag IN (0, 1)),
    CHECK (tenure BETWEEN 0 AND 72)
);

-- Indexes on the columns we group and filter by most
CREATE INDEX idx_contract ON telco_churn (contract);
CREATE INDEX idx_segment ON telco_churn (contract, internet_service, payment_method);


-- ---------------------------------------------------------------------------
-- Load the data (pick one option)
-- ---------------------------------------------------------------------------

-- Option A (easiest): MySQL Workbench > right-click telco_churn > Table Data Import Wizard
--   > pick data/processed/telco_churn_clean.csv > "Use existing table" > map columns in order.

-- Option B: run sql/load_data.py from the project root.

-- Option C: LOAD DATA (needs local_infile enabled on the server and in the connection).
-- LOAD DATA LOCAL INFILE 'C:/path/to/Customer_Churn_Analysis/data/processed/telco_churn_clean.csv'
-- INTO TABLE telco_churn
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 LINES;


-- Quick checks after loading: 7043 rows, 1869 churned, no duplicate customers
SELECT
    COUNT(*) AS total_rows,
    SUM(churn_flag) AS churned,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM telco_churn;
