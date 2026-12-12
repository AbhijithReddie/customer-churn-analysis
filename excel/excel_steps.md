# Excel Steps - Pivot Tables, Pivot Chart and Slicer

Open `excel/Customer_Churn_Analysis.xlsx`. The data is on the **Data** sheet as an Excel table
called **Customers** (7,043 rows). Build everything below from that table.

The finished workbook already has a formula-driven Dashboard, Analysis and Segments sheet.
This guide is the hands-on part: build the same views with pivot tables so you learn both ways.
Check your work against the Analysis sheet: 7,043 customers, 1,869 churned (26.5%).

---

## Pivot Table 1 - Churn by Contract

1. Click any cell inside the Customers table.
2. Go to **Insert > PivotTable**. The range should already show `Customers`.
3. Choose **New Worksheet** and click OK. Rename the new sheet to `Pivot - Contract`.
4. In the PivotTable Fields pane, drag:
   - `Contract` to **Rows**
   - `Churn` to **Columns**
   - `Customer ID` to **Values** (it becomes "Count of Customer ID")
5. You now see churned and retained counts per contract. To turn them into rates:
   right-click any number > **Show Values As > % of Row Total**.
6. Rename the value header: click "Count of Customer ID" in the pivot and type `Customers`.

Expected result (Churn = Yes column):

| Contract       | Churn Rate |
|----------------|-----------:|
| Month-to-month | 42.7%      |
| One year       | 11.3%      |
| Two year       | 2.8%       |

---

## Pivot Table 2 - Churn by Internet Service

1. Click inside the Customers table again (on the Data sheet).
2. **Insert > PivotTable > New Worksheet**. Rename the sheet to `Pivot - Internet`.
3. Drag:
   - `Internet Service` to **Rows**
   - `Churn` to **Columns**
   - `Customer ID` to **Values**
4. Right-click a number > **Show Values As > % of Row Total**.

Look for which internet type has the highest churn rate. (Hint: it is not DSL.)

---

## Pivot Chart - Churn Rate by Contract

1. Go to the `Pivot - Contract` sheet and click inside the pivot table.
2. Go to **PivotTable Analyze > PivotChart**.
3. Pick **Column > 100% Stacked Column** and click OK.
4. Clean it up:
   - Click the chart title and type: `Churn Rate by Contract Type`
   - **Chart Design > Add Chart Element > Axis Titles**: set the horizontal one to
     `Contract Type` and the vertical one to `Share of Customers`
   - Format the "Yes" bars in red and the "No" bars in grey so churn stands out
     (right-click a bar > Format Data Series > Fill).
   - Right-click the field buttons on the chart > **Hide All Field Buttons on Chart**.

---

## Slicer - Filter Both Pivots at Once

1. Click inside the `Pivot - Contract` pivot table.
2. Go to **PivotTable Analyze > Insert Slicer**.
3. Tick `Payment Method` and click OK.
4. Connect the slicer to the second pivot too:
   right-click the slicer > **Report Connections** > tick both pivot tables > OK.
5. Click "Electronic check" in the slicer and watch both pivots and the chart update.
   Hold Ctrl to select more than one payment method. Click the clear-filter icon
   (top right of the slicer) to reset.

---

## What to Notice

- Month-to-month customers churn far more than customers on 1 or 2 year contracts.
- Fiber optic customers churn more than DSL customers.
- With the slicer on "Electronic check", churn rates jump for almost every group.

Save the file when you are done. These are the questions we will confirm properly
with SQL (Phase 3) and Python (Phase 4).
