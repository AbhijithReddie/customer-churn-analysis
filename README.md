# Customer Churn Analysis

An end-to-end churn analysis of 7,043 telecom customers using **Excel, SQL (MySQL), Python and Power BI**.

**Headline:** 26.5% of customers have churned, taking **$139,131 of monthly revenue** (30.5% of the total) with them.
Most of the loss comes from one group: new, month-to-month, fiber optic customers who pay by electronic check.
**1,107 active customers** still fit the high-risk profile, worth **$82,702 a month**.

---

## 1. Business Problem

The telecom company is losing customers every month. The goal is to find out:

- **Who** is churning
- **Why** they are churning
- **How much** revenue is being lost
- **What** the business should do, and **who** to contact first

---

## 2. Dataset

- **Source:** [IBM Telco Customer Churn (Kaggle)](https://www.kaggle.com/datasets/blastchar/telco-customer-churn)
- **Size:** 7,043 customers, 21 columns, one row per customer
- **Contents:** demographics, account details (tenure, contract, payment, charges), services
  (phone, internet, add-ons, streaming) and a churn flag (left in the last month)
- **Data issues fixed:**
  - `TotalCharges` was stored as text, with 11 blanks. All 11 were brand-new customers (tenure 0), so they were set to 0.
  - `SeniorCitizen` was 0/1, so it was recoded to No/Yes to match the other columns.

---

## 3. Tools Used

| Tool | What it was used for |
|---|---|
| **Excel** | Interactive dashboard driven by dropdown filters (COUNTIFS / SUMIFS / AVERAGEIFS), pivot tables with slicers, segment tables, a ranked segment league table, formula-based helper columns on an Excel table |
| **SQL** (MySQL 8) | 25 business queries in 3 scripts: churn rates by segment, revenue lost, window functions (RANK, ROW_NUMBER, NTILE, running totals), CTEs, two reporting views, a risk score and a retention call list |
| **Python** (pandas, matplotlib, seaborn) | Data cleaning, feature creation, exploratory analysis, segment ranking and revenue impact scenarios |
| **Power BI** | 6-page report: Power Query transformations, 56 DAX measures, a rule-based risk score, bookmark navigation, synced slicers, a report-page tooltip and a what-if scenario |

---

## 4. Approach

| Phase | What was done |
|---|---|
| 1. Excel | First business view of the data: formula dashboard with filters, segment tables, league table. |
| 2. Cleaning (Python) | Fixed `TotalCharges`, recoded `SeniorCitizen`, added `tenure_group` and `churn_flag`, saved a clean CSV. |
| 3. SQL | Loaded the clean data into MySQL and answered 25 business questions, from churn rates to a scored retention call list. |
| 4. EDA (Python) | Charted churn by every key feature and wrote an insight under each chart. |
| 5. Segments and impact (Python) | Ranked segments by lost revenue, found the active at-risk customers and sized each recommendation. |
| 6. Power BI | Rebuilt the cleaning in Power Query from the raw file, modelled the measures in DAX and built the report. |
| 7. Insights | Turned the findings into recommendations with estimated revenue impact. |

---

## 5. Key Insights

1. **Contract type is the biggest driver.** Month-to-month customers churn at **42.7%**, against **2.8%** on two-year contracts. They account for 89% of all churn.
2. **The first year is the danger zone.** **47.4%** of customers in their first 12 months churn, against 9.5% of those who have stayed 4+ years. Churned customers stayed 18 months on average, retained customers 38.
3. **Fiber optic customers churn at 41.9%**, more than double DSL (19.0%). Fiber is the premium product, so this points to a price or service quality problem.
4. **Electronic check users churn at 45.3%**, about 3x more than customers on automatic bank or card payments (16.0%).
5. **Support add-ons protect customers.** Internet customers with none of the four add-ons (security, backup, device protection, tech support) churn at **56.7%**; with all four, **5.3%**.
6. **One segment drives half the revenue loss.** Month-to-month + fiber optic + electronic check customers are 19% of the base but **42% of churners** and **49% of lost revenue** ($68,282 a month), with a **60.4%** churn rate.
7. **A simple risk score separates churners well.** Scoring the six strongest signals (0 to 7 points) splits customers into tiers that churn at **55% (high)**, **22% (medium)** and **5% (low)**. Customers scoring 7 churn at 74%.
8. **The problem is still live.** **1,107 active customers** sit in the high risk tier, paying **$82,702 a month**. At the tier's historical rate, about **610** of them will leave without action.

---

## 6. Business Recommendations

1. **Offer contract upgrades to month-to-month customers.** A discount or a free add-on for moving to a 1-year contract, starting with customers in their first 12 months.
2. **Move electronic check users to auto-pay.** A small one-time credit for switching to automatic bank transfer or credit card payment.
3. **Bundle tech support and online security.** Free for the first 6 months for new fiber customers, so they see the value before the trial ends.
4. **Review fiber optic pricing and service quality.** Churned fiber customers paid $88 a month on average. Check competitor prices and outage and complaint data.
5. **Run a first-year onboarding program.** Check-in calls at months 1, 3 and 6, because most churn happens before month 12.

Start with the **Retention Actions** page in Power BI: it lists the 1,107 active high-risk customers, sorted by monthly charge, each with a recommended next action (535 onboarding calls, 379 auto-pay credits, 193 security and support trials).

---

## 7. Estimated Impact

Figures for the first five rows come from `notebooks/03_segment_and_impact.ipynb` (saved to `data/processed/impact_scenarios.csv`).
"Revenue saved" means the monthly charges kept from customers who would otherwise have left.

| Action | Assumption | Customers Kept | Revenue Saved per Month | Per Year |
|---|---|---:|---:|---:|
| Target the top-loss segment | Cut churn in the M2M + Fiber + E-check segment by 10% | ~79 | **~$6,800** | ~$82,000 |
| Contract upgrade offer | 10% of M2M customers (388) move to 1-year and churn at the 1-year rate (11.3% instead of 42.7%) | ~122 | **~$8,100** | ~$97,000 |
| Auto-pay switch | 25% of e-check users (591) move to auto-pay and churn at the auto-pay rate (16.0% instead of 45.3%) | ~173 | **~$13,200** | ~$159,000 |
| Tech support bundle | Cut churn among customers without tech support by 10% | ~145 | **~$11,100** | ~$133,000 |
| Overall target | Cut total churn by 10% | ~187 | **~$13,900** | ~$167,000 |
| Retention campaign (Power BI what-if) | Cut expected churn among the 1,107 at-risk customers by 20% | ~122 | **~$9,100** | ~$109,000 |

**Notes:**
- The scenarios overlap (many customers fall into several groups), so do not add them together.
- They do not subtract the cost of discounts or credits.
- The data shows correlation, not cause. Each offer should be tested on a small group first (an A/B test) before full rollout.

---

## 8. Dashboards

### Power BI report (`powerbi/Customer_Churn_Dashboard.pbip`)

Light theme with large, readable text (12-14 pt titles, 10-11 pt labels, 24 pt KPI values), sidebar navigation,
five slicers synced across all pages, a "Clear all filters" button, an "About this report" panel on every page
and a hover tooltip page (Segment Snapshot) on most charts.

| Page | What it answers |
|---|---|
| Executive Overview | KPIs, churn by contract, customers and churn rate by tenure, revenue lost by tenure group and by payment method, churn by internet service, key insights |
| Customer Profile | Churn curve by tenure month, contract mix, churn by gender, senior citizen, partner and dependents |
| Churn Drivers | Driver picker (six bookmarks: contract, tenure, internet, payment, monthly bill, tech support), add-ons effect, contract x tenure heatmap, auto-pay vs manual |
| Revenue Impact | Revenue KPIs, waterfall of lost revenue by contract, revenue lost by monthly bill band, cost-vs-risk toggle (bookmarks), bills of churned vs retained |
| Risk Segments | Churn rate by risk score, contract x internet heatmap, segment league table with data bars |
| Retention Actions | The 1,107 active high-risk customers, recommended action for each, what-if campaign savings |

How to open it and how it is built: see [`powerbi/README.md`](powerbi/README.md).

| | |
|---|---|
| ![Executive Overview](images/dashboard_overview.png) | ![Customer Profile](images/dashboard_profile.png) |
| ![Churn Drivers](images/dashboard_drivers.png) | ![Revenue Impact](images/dashboard_revenue.png) |
| ![Risk Segments](images/dashboard_risk.png) | ![Retention Actions](images/dashboard_actions.png) |

### Excel workbook (`excel/Customer_Churn_Analysis.xlsx`)

A two-colour corporate palette (navy primary, orange accent), Arial throughout, no gridlines on report sheets.

| Sheet | Contents |
|---|---|
| Data | The raw data, plain and unformatted, as one Excel table (`Customers`), plus formula columns: churn flag, tenure group, charge band, add-on count, risk score, risk tier |
| Dashboard | Four dropdown filters (contract, internet, payment, senior); KPI tiles and four charts recalculate with COUNTIFS / SUMIFS |
| Pivots | Four pivot tables (churn by contract, contract x tenure, revenue lost by payment, risk tier) with three slicers that filter all of them |
| Analysis | Churn rate, gap to the company average and revenue lost across nine dimensions |
| Segments | All contract x internet x payment combinations ranked by lost revenue, with a running (Pareto) share |
| Notes | Data source, cleaning steps and definitions |

![Excel Dashboard](images/excel_dashboard.png)

### Key charts (Python)

| | |
|---|---|
| ![Churn Distribution](images/01_churn_distribution.png) | ![Churn by Contract](images/02_churn_by_contract.png) |
| ![Churn by Tenure](images/03_churn_by_tenure.png) | ![Churn by Internet Service](images/04_churn_by_internet.png) |
| ![Churn by Payment Method](images/05_churn_by_payment.png) | ![Monthly Charges vs Churn](images/06_monthly_charges_vs_churn.png) |
| ![Churn by Add-ons](images/07_churn_by_addons.png) | ![Contract x Tenure](images/08_contract_tenure_heatmap.png) |

![Revenue Lost by Segment](images/09_revenue_lost_by_segment.png)

---

## 9. Project Structure

```
Customer_Churn_Analysis/
├── data/
│   ├── raw/                           # Original Kaggle CSV (also the Power BI source)
│   └── processed/                     # telco_churn_clean.csv, impact_scenarios.csv
├── excel/
│   ├── Customer_Churn_Analysis.xlsx   # Data, Dashboard, Pivots, Analysis, Segments, Notes
│   └── excel_steps.md                 # Practice guide: pivot tables, pivot chart, slicer
├── notebooks/
│   ├── 01_data_cleaning.ipynb
│   ├── 02_eda.ipynb
│   └── 03_segment_and_impact.ipynb
├── sql/
│   ├── 01_create_table.sql
│   ├── load_data.py
│   ├── 02_business_queries.sql
│   ├── 03_advanced_analysis.sql
│   ├── 04_risk_and_retention.sql
│   └── query_results.md
├── powerbi/
│   ├── Customer_Churn_Dashboard.pbip  # Open this in Power BI Desktop
│   ├── Customer_Churn_Dashboard.Report/
│   ├── Customer_Churn_Dashboard.SemanticModel/
│   ├── ChurnInsightLight.theme.json
│   └── README.md                      # How to open, data model, DAX, pages
├── images/                            # Python charts and dashboard screenshots
├── requirements.txt
└── README.md
```

### How to run

```
pip install -r requirements.txt
jupyter notebook
```

- **Notebooks:** run `01_data_cleaning`, `02_eda`, `03_segment_and_impact` in order.
- **SQL (MySQL Workbench):** run `sql/01_create_table.sql`, load the clean CSV (Table Data Import Wizard or `python sql/load_data.py`), then run `02`, `03` and `04`. Results with insights are in `sql/query_results.md`.
- **Power BI:** open `powerbi/Customer_Churn_Dashboard.pbip` and click Refresh (see `powerbi/README.md` if the data path differs).
- **Excel:** open `excel/Customer_Churn_Analysis.xlsx` and change the dropdowns on the Dashboard sheet.
