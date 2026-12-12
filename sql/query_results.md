# SQL Query Results

Results of all 25 queries in `02_business_queries.sql`, `03_advanced_analysis.sql` and `04_risk_and_retention.sql`
on the clean data (7,043 customers), run on MySQL 8 syntax. Every number below was checked against the raw data.

## Q1. Overall churn rate

| Total Customers | Churned | Churn Rate |
|---:|---:|---:|
| 7,043 | 1,869 | 26.54% |

**Insight:** About 1 in 4 customers has left, which is a serious retention problem.

## Q2. Churn rate by contract type

| Contract | Customers | Churned | Churn Rate |
|---|---:|---:|---:|
| Month-to-month | 3,875 | 1,655 | 42.71% |
| One year | 1,473 | 166 | 11.27% |
| Two year | 1,695 | 48 | 2.83% |

**Insight:** Month-to-month customers churn 15x more than two-year customers and make up 89% of all churn.

## Q3. Churn rate by tenure group

| Tenure (months) | Customers | Churned | Churn Rate |
|---|---:|---:|---:|
| 0-12 | 2,186 | 1,037 | 47.44% |
| 13-24 | 1,024 | 294 | 28.71% |
| 25-48 | 1,594 | 325 | 20.39% |
| 49-72 | 2,239 | 213 | 9.51% |

**Insight:** Almost half of first-year customers leave; the first 12 months are the danger zone.

## Q4. Churn rate by internet service

| Internet Service | Customers | Churned | Churn Rate |
|---|---:|---:|---:|
| Fiber optic | 3,096 | 1,297 | 41.89% |
| DSL | 2,421 | 459 | 18.96% |
| No internet | 1,526 | 113 | 7.40% |

**Insight:** Fiber optic customers churn at more than double the DSL rate, which points to a price or service quality issue.

## Q5. Churn rate by payment method

| Payment Method | Customers | Churned | Churn Rate |
|---|---:|---:|---:|
| Electronic check | 2,365 | 1,071 | 45.29% |
| Mailed check | 1,612 | 308 | 19.11% |
| Bank transfer (automatic) | 1,544 | 258 | 16.71% |
| Credit card (automatic) | 1,522 | 232 | 15.24% |

**Insight:** Electronic check users churn about 3x more than customers on automatic payments.

## Q6. Tech support and online security

| Tech Support | Churn Rate |   | Online Security | Churn Rate |
|---|---:|---|---|---:|
| No | 41.64% |   | No | 41.77% |
| Yes | 15.17% |   | Yes | 14.61% |
| No internet service | 7.40% |   | No internet service | 7.40% |

**Insight:** Customers without tech support or online security churn nearly 3x more than those who have them.

## Q7. Monthly revenue lost to churn

| Total Monthly Revenue | Monthly Revenue Lost | % of Revenue | Annual Revenue Lost |
|---:|---:|---:|---:|
| $456,117 | $139,131 | 30.5% | $1,669,570 |

**Insight:** Churned customers took 30.5% of monthly revenue with them, more than their 26.5% share of customers, because they paid more per month.

## Q8. Churned vs retained customers

| Churn | Customers | Avg Tenure (months) | Avg Monthly Charges | Avg Total Charges |
|---|---:|---:|---:|---:|
| No | 5,174 | 37.6 | $61.27 | $2,549.91 |
| Yes | 1,869 | 18.0 | $74.44 | $1,531.80 |

**Insight:** Churned customers are newer (half the tenure) and pay about $13 more per month than retained customers.

## Q9. Highest-risk segments (min. 100 customers)

| Contract | Internet | Payment | Customers | Churn Rate | Monthly Revenue Lost |
|---|---|---|---:|---:|---:|
| Month-to-month | Fiber optic | Electronic check | 1,307 | 60.37% | $68,282 |
| Month-to-month | Fiber optic | Mailed check | 201 | 50.75% | $8,407 |
| Month-to-month | Fiber optic | Bank transfer (automatic) | 327 | 45.57% | $13,062 |
| Month-to-month | Fiber optic | Credit card (automatic) | 293 | 41.64% | $10,731 |
| Month-to-month | DSL | Electronic check | 474 | 40.51% | $8,776 |

**Insight:** Month-to-month + Fiber optic + Electronic check is the biggest problem: 19% of customers, 42% of all churners and 49% of lost revenue.

## Q10. Senior citizens vs others

| Senior Citizen | Customers | Churned | Churn Rate |
|---|---:|---:|---:|
| Yes | 1,142 | 476 | 41.68% |
| No | 5,901 | 1,393 | 23.61% |

**Insight:** Seniors churn about 1.8x as often as other customers, but they are only 16% of the customer base.

---

# Advanced Analysis (`sql/03_advanced_analysis.sql`)

## Q11. Share of lost revenue by contract

| Contract | Monthly Revenue Lost | Share of Lost Revenue |
|---|---:|---:|
| Month-to-month | $120,847 | 86.9% |
| One year | $14,118 | 10.2% |
| Two year | $4,165 | 3.0% |

**Insight:** Nearly 87% of lost revenue comes from month-to-month customers, so contract upgrades are where the money is.

## Q12. Segments ranked by monthly revenue lost (top 5)

| Rank | Contract | Internet | Payment | Customers | Churn Rate | Monthly Revenue Lost |
|---:|---|---|---|---:|---:|---:|
| 1 | Month-to-month | Fiber optic | Electronic check | 1,307 | 60.37% | $68,282 |
| 2 | Month-to-month | Fiber optic | Bank transfer (automatic) | 327 | 45.57% | $13,062 |
| 3 | Month-to-month | Fiber optic | Credit card (automatic) | 293 | 41.64% | $10,731 |
| 4 | Month-to-month | DSL | Electronic check | 474 | 40.51% | $8,776 |
| 5 | Month-to-month | Fiber optic | Mailed check | 201 | 50.75% | $8,407 |

**Insight:** The top segment loses 5x more revenue than the next one; it should be the first target for any retention campaign.

## Q13. Churn by number of add-on services (internet customers only)

| Add-ons (security, backup, protection, support) | Customers | Churn Rate |
|---:|---:|---:|
| 0 | 1,267 | 56.67% |
| 1 | 1,467 | 38.85% |
| 2 | 1,372 | 23.76% |
| 3 | 941 | 12.43% |
| 4 | 470 | 5.32% |

**Insight:** Every extra add-on cuts churn sharply: customers with none churn at 57%, customers with all four at 5%. Bundling add-ons is a strong retention lever.

## Q14. Contract x tenure group

| Contract | 0-12 | 13-24 | 25-48 | 49-72 |
|---|---:|---:|---:|---:|
| Month-to-month | 51.35% | 37.72% | 32.92% | 26.02% |
| One year | 10.48% | 8.12% | 10.62% | 12.93% |
| Two year | 0.00% | 0.00% | 2.19% | 3.33% |

**Insight:** Even long-standing month-to-month customers churn at 26%, more than any one- or two-year group. Contract type matters more than tenure.

## Q15. Active customers still in the top-loss segment

| Active Segment Customers | Monthly Revenue at Risk | Avg Tenure |
|---:|---:|---:|
| 518 | $45,667 | 25.4 months |

**Insight:** 518 current customers (Month-to-month + Fiber + Electronic check) are still with us and worth $45,667 a month. This is the core of the retention campaign: 497 of these 518 are also in the Power BI high risk tier (score 5+), which adds 610 more active customers for 1,107 in total.

## Q16. View `vw_segment_summary`

A reusable view with one row per contract / internet / payment segment (customers, churned, churn rate, revenue lost).
Query it like a table, for example `SELECT * FROM vw_segment_summary WHERE total_customers >= 100 ORDER BY churn_rate_pct DESC;`

## Q17. View `vw_customer_risk`

One row per customer with a 0-7 risk score, a risk tier (High 5+, Medium 3-4, Low 0-2) and a recommended action.
Same rules as the Power BI model, so both tools give the same numbers.

## Q18. Churn rate by risk tier

| Risk Tier | Customers | Churned | Churn Rate | Monthly Revenue Lost |
|---|---:|---:|---:|---:|
| High | 2,467 | 1,360 | 55.13% | $105,514 |
| Medium | 1,666 | 367 | 22.03% | $22,954 |
| Low | 2,910 | 142 | 4.88% | $10,662 |

**Insight:** The simple score works: high-tier customers churn 11x more than low-tier ones and account for 76% of lost revenue.

## Q19. Churn rate by risk score

| Score | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Customers | 1,354 | 821 | 735 | 949 | 717 | 984 | 939 | 544 |
| Churn Rate | 1.92% | 5.85% | 9.25% | 19.70% | 25.10% | 41.46% | 58.25% | 74.45% |

**Insight:** Churn rises with every point of the score, from 2% to 74%, with no reversals.

## Q20. Active high-risk customers

| At-Risk Customers | Monthly Revenue at Risk | Annual Revenue at Risk | Avg Tenure |
|---:|---:|---:|---:|
| 1,107 | $82,702 | $992,420 | 20.7 months |

**Insight:** 1,107 customers who have not left yet share the profile of past churners. They are the retention target list.

## Q21. Target customers by recommended action

| Recommended Action | Customers | Monthly Revenue at Risk |
|---|---:|---:|
| Onboarding call + 1-year offer | 535 | $34,250 |
| Auto-pay switch credit | 379 | $31,922 |
| Free security & support trial | 193 | $16,530 |

**Insight:** Half of the target list is new month-to-month customers, so a first-year onboarding program is the biggest single action.

## Q22. Retention call list (top 5 of 20)

| # | Customer | Tenure | Contract | Internet | Payment | Monthly Charge | Score | Action |
|---:|---|---:|---|---|---|---:|---:|---|
| 1 | 6710-HSJRD | 61 | Month-to-month | Fiber optic | Electronic check | $114.10 | 5 | Auto-pay switch credit |
| 2 | 2587-EKXTS | 44 | Month-to-month | Fiber optic | Electronic check | $111.50 | 5 | Auto-pay switch credit |
| 3 | 3292-PBZEJ | 11 | Month-to-month | Fiber optic | Electronic check | $111.40 | 6 | Onboarding call + 1-year offer |
| 4 | 6168-YBYNP | 59 | Month-to-month | Fiber optic | Electronic check | $111.35 | 5 | Auto-pay switch credit |
| 5 | 2067-QYTCF | 64 | Month-to-month | Fiber optic | Electronic check | $111.15 | 5 | Auto-pay switch credit |

**Insight:** The most valuable at-risk customers are long-standing fiber customers paying by electronic check, so an auto-pay offer is the first call for them.

## Q23. Retention campaign scenarios

| Churn Reduction | Expected Churners | Customers Saved | Revenue Saved / Month | Revenue Saved / Year |
|---|---:|---:|---:|---:|
| 10% | 610 | 61 | $4,559 | $54,710 |
| 20% | 610 | 122 | $9,118 | $109,420 |
| 30% | 610 | 183 | $13,677 | $164,129 |

**Insight:** If at-risk customers churn like past high-tier customers (55%), about 610 will leave. Each 10 points of churn the campaign prevents is worth about $55K a year. These are simple scenarios, not a forecast.

## Q24. Pareto of lost revenue by segment

| Contract | Internet | Payment | Revenue Lost / Month | Share | Cumulative |
|---|---|---|---:|---:|---:|
| Month-to-month | Fiber optic | Electronic check | $68,282 | 49.1% | 49.1% |
| Month-to-month | Fiber optic | Bank transfer (automatic) | $13,062 | 9.4% | 58.5% |
| Month-to-month | Fiber optic | Credit card (automatic) | $10,731 | 7.7% | 66.2% |
| Month-to-month | DSL | Electronic check | $8,776 | 6.3% | 72.5% |
| Month-to-month | Fiber optic | Mailed check | $8,407 | 6.0% | 78.5% |

**Insight:** 5 of the 36 segments explain 78.5% of lost revenue, and all five are month-to-month.

## Q25. Churn rate by monthly charge quartile

| Quartile | Charge Range | Customers | Churn Rate |
|---:|---|---:|---:|
| 1 | $18.25 - $35.50 | 1,761 | 11.24% |
| 2 | $35.50 - $70.35 | 1,761 | 24.65% |
| 3 | $70.35 - $89.85 | 1,761 | 37.37% |
| 4 | $89.85 - $118.75 | 1,760 | 32.90% |

**Insight:** Churn peaks in the third quartile ($70-$90), not at the top price. Mid-to-high bills on month-to-month plans are where customers feel least loyal.

