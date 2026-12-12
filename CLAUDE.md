# Customer Churn Analysis - Project Rules

End-to-end churn analysis portfolio project (Excel, Python, SQL/MySQL, Power BI)
on the IBM Telco Customer Churn dataset. Work one phase at a time and stop after each
phase for review.

## Coding Style Rules (apply to every file)

- Keep code as simple as possible. Write it the way a normal data analyst writes it,
  not like a software engineer showing off.
- Use common, well-known pandas / matplotlib / seaborn methods only
  (read_csv, head, info, describe, isnull, value_counts, groupby, mean, sum,
  replace, astype, to_numeric, cut, merge, to_csv, plt.bar, sns.countplot, etc.).
- Do not pass extra parameters unless they are actually needed.
  Good: df.groupby('Contract')['Churn'].mean()
  Bad: long chains or methods with 5+ arguments for no reason.
- No functions or classes unless the same logic is repeated 3+ times.
- No complex one-liners, no lambda chains, no list comprehensions where a simple
  line works.
- In Jupyter notebooks: one operation per cell. Add a short markdown cell above each
  section explaining what we are doing and why (1-2 lines).
- Comments: short, one line, only where they help. No big paragraphs.
- Clear variable names (churn_rate, monthly_revenue_lost), not df2, temp, x.
- No emojis anywhere in code, comments, or outputs.
- Every chart must have a title and axis labels. Keep the charts clean and simple.
- SQL: uppercase keywords, one clause per line, simple CTEs only when they make it
  easier to read. Put a one-line comment above each query saying the business
  question it answers.

## Key Paths

- Raw data: data/raw/WA_Fn-UseC_-Telco-Customer-Churn.csv
- Clean data: data/processed/telco_churn_clean.csv
- Excel workbook: excel/Customer_Churn_Analysis.xlsx
- Power BI project: powerbi/Customer_Churn_Dashboard.pbip (TMDL model + PBIR report, source = raw CSV)

## Review

Run the `data-analysis-reviewer` agent (.claude/agents/data-analysis-reviewer.md) after any change
to numbers, DAX, report pages or docs, then apply its fixes.
