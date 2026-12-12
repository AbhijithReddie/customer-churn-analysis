# Power BI Report - Customer Churn Dashboard

A 6-page report saved as a Power BI Project (`.pbip`): the data model is stored as TMDL text files and the
report as PBIR JSON files, so every change is readable in Git.

## Open it

1. Double-click `Customer_Churn_Dashboard.pbip` (Power BI Desktop, 2025 or later).
2. Click **Home > Refresh**. The model loads the raw Kaggle file from `data/raw/`.
3. If you moved the project folder, the refresh fails with "file not found". Go to
   **Home > Transform data > Edit parameters**, set `DataFolder` to your
   `...\Customer_Churn_Analysis\data\raw\` path (keep the trailing backslash) and refresh again.
4. To share it as a single file: **File > Save as > .pbix**.

Buttons, the sidebar menu and the driver pills are clickable images. In Desktop hold **Ctrl** while clicking;
in the Power BI Service a normal click works.

## Data model

| Table | Type | Purpose |
|---|---|---|
| `Customers` | Fact (Power Query, 7,043 rows) | One row per customer, cleaned and enriched |
| `_Measures` | Measure table | All 56 DAX measures, in display folders |
| `Churn Reduction` | What-if table (10%, 20%, 30%) | Drives the scenario on the Retention Actions page |

### Power Query steps (`Customers`)

| Step | What it does |
|---|---|
| Source, PromotedHeaders | Reads the raw Kaggle CSV from the `DataFolder` parameter |
| FixedBlankTotalCharges | 11 blank `TotalCharges` (tenure 0, never billed) become 0 |
| ChangedTypes | Explicit types for every column (en-US locale) |
| RecodedSeniorCitizen | 0/1 to No/Yes |
| RenamedColumns | Friendly names (`Tenure Months`, `Monthly Charges`, ...) |
| Churn Flag, Churn Status | 1/0 flag and Churned/Retained label (the original `Churn` column is removed) |
| Tenure Group (+ order) | 0-12, 13-24, 25-48, 49-72 months |
| Charge Band (+ order) | Under $35, $35-$70, $70-$95, $95+ |
| Contract Order | Sorts contracts Month-to-month, One year, Two year |
| Payment Type | Auto-pay vs Manual |
| Add-on Count, Add-ons (+ order) | Number of protection/support add-ons, and a label for charts |
| Risk Score | +2 month-to-month, +1 each for fiber optic, electronic check, first 12 months, no tech support, no online security (0-7) |
| Risk Tier (+ order) | High = 5+, Medium = 3-4, Low = 0-2 |
| Recommended Action | Next best action for retention outreach |

Every label column is sorted by its hidden order column, so charts always read in a logical order.

### Risk score check

| Tier | Customers | Churn rate |
|---|---:|---:|
| High (5-7) | 2,467 | 55.1% |
| Medium (3-4) | 1,666 | 22.0% |
| Low (0-2) | 2,910 | 4.9% |

## DAX measures

Ratios use `DIVIDE`. Status filters use `KEEPFILTERS` so they respect slicers instead of overriding them.

### Customers

**Total Customers** - All customers in the current filter context.
```dax
COUNTROWS ( Customers )
```
**Churned Customers** - Customers who left in the last month.
```dax
CALCULATE ( COUNTROWS ( Customers ), KEEPFILTERS ( Customers[Churn Status] = "Churned" ) )
```
**Retained Customers** - Customers who are still active.
```dax
CALCULATE ( COUNTROWS ( Customers ), KEEPFILTERS ( Customers[Churn Status] = "Retained" ) )
```

### Rates

**Churn Rate** - Churned customers / total customers. The + 0 shows 0% (not blank) for groups with no churners; groups with no customers stay blank.
```dax
DIVIDE ( [Churned Customers] + 0, [Total Customers] )
```
**Retention Rate** - Retained customers / total customers.
```dax
DIVIDE ( [Retained Customers], [Total Customers] )
```
**Overall Churn Rate** - Churn rate of the whole customer base, ignoring all filters. Used as the benchmark line.
```dax
CALCULATE ( [Churn Rate], REMOVEFILTERS ( Customers ) )
```
**Churn Rate vs Overall** - Gap between the current churn rate and the overall churn rate.
```dax
[Churn Rate] - [Overall Churn Rate]
```
**Churn Rate Color** - Bar colour by severity: red 40%+, amber 25-40%, indigo below 25%.
```dax
VAR Rate = [Churn Rate]
RETURN
    SWITCH (
        TRUE (),
        ISBLANK ( Rate ), BLANK (),
        Rate >= 0.40, "#E5484D",
        Rate >= 0.25, "#F59E0B",
        "#4F46E5"
    )
```
**Churn Heat Color** - Heatmap cell colour for churn rate.
```dax
VAR Rate = [Churn Rate]
RETURN
    SWITCH (
        TRUE (),
        ISBLANK ( Rate ), BLANK (),
        Rate >= 0.50, "#E5484D",
        Rate >= 0.35, "#F0898C",
        Rate >= 0.20, "#F8C4C6",
        Rate >= 0.10, "#FCE7E8",
        "#F8FAFC"
    )
```
**Risk Tier Color** - Bar colour by risk tier.
```dax
SWITCH ( SELECTEDVALUE ( Customers[Risk Tier] ), "High", "#E5484D", "Medium", "#F59E0B", "Low", "#4F46E5" )
```
**Churn Heat Font Color** - Keeps heatmap text readable on dark cells.
```dax
IF ( [Churn Rate] >= 0.50, "#FFFFFF", "#0F172A" )
```

### Revenue

**Monthly Revenue** - Total monthly charges billed.
```dax
SUM ( Customers[Monthly Charges] )
```
**Monthly Revenue Lost** - Monthly charges of customers who churned.
```dax
CALCULATE ( [Monthly Revenue], KEEPFILTERS ( Customers[Churn Status] = "Churned" ) )
```
**Monthly Revenue Retained** - Monthly charges of active customers.
```dax
CALCULATE ( [Monthly Revenue], KEEPFILTERS ( Customers[Churn Status] = "Retained" ) )
```
**Annual Revenue Lost** - Monthly revenue lost x 12.
```dax
[Monthly Revenue Lost] * 12
```
**Revenue Lost %** - Share of monthly revenue that left with churned customers.
```dax
DIVIDE ( [Monthly Revenue Lost], [Monthly Revenue] )
```
**ARPU** - Average monthly revenue per customer.
```dax
DIVIDE ( [Monthly Revenue], [Total Customers] )
```
**Avg Charge Churned** - Average monthly charge of churned customers.
```dax
DIVIDE ( [Monthly Revenue Lost], [Churned Customers] )
```
**Avg Charge Retained** - Average monthly charge of retained customers.
```dax
DIVIDE ( [Monthly Revenue Retained], [Retained Customers] )
```

### Profile

**Avg Tenure** - Average months as a customer.
```dax
AVERAGE ( Customers[Tenure Months] )
```
**Avg Tenure Churned** - Average tenure of churned customers.
```dax
CALCULATE ( [Avg Tenure], KEEPFILTERS ( Customers[Churn Status] = "Churned" ) )
```
**Avg Tenure Retained** - Average tenure of retained customers.
```dax
CALCULATE ( [Avg Tenure], KEEPFILTERS ( Customers[Churn Status] = "Retained" ) )
```
**Avg Add-ons** - Average number of protection/support add-ons (internet customers only).
```dax
CALCULATE ( AVERAGE ( Customers[Add-on Count] ), KEEPFILTERS ( Customers[Internet Service] <> "No" ) )
```
**Month-to-Month Share** - Share of customers on month-to-month contracts.
```dax
DIVIDE ( CALCULATE ( [Total Customers], KEEPFILTERS ( Customers[Contract] = "Month-to-month" ) ), [Total Customers] )
```

### Risk

**High Risk Customers** - Customers with a risk score of 5 or more.
```dax
CALCULATE ( [Total Customers], KEEPFILTERS ( Customers[Risk Tier] = "High" ) )
```
**High Risk Share** - Share of customers in the high risk tier.
```dax
DIVIDE ( [High Risk Customers], [Total Customers] )
```
**High Risk Churn Rate** - Historical churn rate of the high risk tier.
```dax
CALCULATE ( [Churn Rate], Customers[Risk Tier] = "High", REMOVEFILTERS ( Customers[Churn Status] ) )
```
**Low Risk Churn Rate** - Historical churn rate of the low risk tier.
```dax
CALCULATE ( [Churn Rate], Customers[Risk Tier] = "Low", REMOVEFILTERS ( Customers[Churn Status] ) )
```
**At-Risk Customers** - Active customers in the high risk tier: the retention target list.
```dax
CALCULATE ( [Total Customers], KEEPFILTERS ( Customers[Risk Tier] = "High" ), KEEPFILTERS ( Customers[Churn Status] = "Retained" ) )
```
**Revenue at Risk** - Monthly revenue from active high risk customers.
```dax
CALCULATE ( [Monthly Revenue], KEEPFILTERS ( Customers[Risk Tier] = "High" ), KEEPFILTERS ( Customers[Churn Status] = "Retained" ) )
```
**Expected Churners** - At-risk customers x historical high risk churn rate.
```dax
[At-Risk Customers] * [High Risk Churn Rate]
```
**Expected Revenue Loss** - Monthly revenue expected to leave if nothing is done.
```dax
[Revenue at Risk] * [High Risk Churn Rate]
```

### Scenario

**Churn Reduction Value** - Selected churn reduction target from the 10/20/30% slicer (20% if nothing is selected).
```dax
SELECTEDVALUE ( 'Churn Reduction'[Churn Reduction], 0.2 )
```
**Customers Saved** - Customers kept if the campaign hits the selected target.
```dax
[Expected Churners] * [Churn Reduction Value]
```
**Monthly Revenue Saved** - Monthly revenue kept if the campaign hits the selected target.
```dax
[Expected Revenue Loss] * [Churn Reduction Value]
```
**Annual Revenue Saved** - Monthly revenue saved x 12.
```dax
[Monthly Revenue Saved] * 12
```

### Labels

Text measures for the header and the dynamic card subtitles: `Filter Summary`, `Retention Subtitle`, `Customers Subtitle`, `Churned Subtitle`, `Churn Rate Subtitle`, `Revenue Lost Subtitle`, `Annual Lost Subtitle`, `Tenure Subtitle`, `Charge Subtitle`, `ARPU Subtitle`, `Add-ons Subtitle`, `M2M Subtitle`, `High Risk Subtitle`, `High Risk Rate Subtitle`, `At-Risk Subtitle`, `Revenue at Risk Subtitle`, `Expected Churners Subtitle`, `Revenue Saved Subtitle`, `Top Loss Segment`, `Top Loss Segment Subtitle`.

## Pages

| # | Page | Visuals |
|---|---|---|
| 1 | Executive Overview | 5 KPI cards with dynamic subtitles, churn by contract (bar, colour by severity), customers + churn rate by tenure (combo), revenue lost by tenure group, revenue lost by payment method, churn by internet service, key insights |
| 2 | Customer Profile | 4 KPI cards, churn curve by tenure month vs overall rate (line), contract mix (donut), churn by gender / senior / partner / dependents |
| 3 | Churn Drivers | Driver picker (6 bookmarked pills), churn by number of add-ons, contract x tenure heatmap (matrix), auto-pay vs manual |
| 4 | Revenue Impact | 4 revenue KPIs, waterfall by contract, revenue lost by monthly bill band, Revenue $ / Churn % toggle (bookmarks), average bill churned vs retained |
| 5 | Risk Segments | 3 KPI cards (incl. the biggest-loss segment as text), churn by risk score, contract x internet heatmap, segment league table with data bars |
| 6 | Retention Actions | Page filtered to active high-risk customers: KPIs, customers by action, revenue at risk by tenure, what-if campaign savings, target list |
| - | Segment Snapshot | Hidden tooltip page (customers, churn rate, revenue lost, tenure) shown when hovering most charts |

### Interactions

- **Navigation:** sidebar menu on every page (current page highlighted).
- **Slicers:** Contract, Internet service, Payment method, Tenure group and Senior citizen, synced across all pages.
- **Clear all filters:** resets every slicer.
- **Bookmarks:** About panel show/hide on every page, the driver picker (6 views) and the revenue lens toggle (2 views).
- **What-if:** the churn reduction target (10/20/30%) updates the scenario cards and the "Revenue saved / year" KPI.

### Colour rules

| Colour | Hex | Meaning |
|---|---|---|
| Indigo | `#4F46E5` | Retained customers, normal values, churn below 25% |
| Rose | `#E5484D` | Churn, lost revenue, churn 40%+ |
| Amber | `#F59E0B` | Warning band (churn 25-40%), revenue at risk |
| Teal | `#14B8A6` | Savings and positive outcomes |

The theme (`ChurnInsightLight.theme.json`) sets readable font sizes (12 pt titles, 10 pt axes and labels, 24 pt card values), white rounded cards with a soft shadow, light gridlines
and table styles, so new visuals match automatically.
