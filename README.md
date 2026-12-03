# Personal Expense Dashboard

A one-page Power BI dashboard using **Excel, SQL Server 2022, and Power BI**. It compares income, expenses, and savings across **January–December 2025**

Annual income is **₹400K**, as specified for this project. Expenses, payment methods, and savings allocations are fictional portfolio data. The sample uses ₹33K income in January–November and ₹37K in December, including an illustrative ₹4K bonus.

![Personal Expense Dashboard design preview](images/dashboard_preview.png)

*Design preview generated from the supplied data. It is not a screenshot captured from Power BI Desktop. The editable native report is in the `power-bi` folder.*

## Four headline KPIs:

| KPI | Full-year value |
| --- | ---: |
| Total Income | ₹400K |
| Total Expenses | ₹287.5K |
| Total Savings | ₹112.5K |
| Saving Rate | 28.1% |

Total Savings is income less expenses. Saving Rate is total savings divided by total income for the selected months, rather than an average of monthly rates. The unrounded annual rate is 28.125%.

## Dashboard contents:

- **Monthly income and expenses:** clustered columns, with an expense amount displayed for every month.
- **Monthly expenses and savings:** a line comparison with all twelve expense values labeled.
- **Expenses by category:** the share of spending across eight categories.
- **Savings by category:** the allocation of cash surplus to three savings categories.
- **Month filter:** explore individual months or a selection of months within 2025.
- **Monthly highlights:** highest monthly expenses and highest monthly savings, including their month names.
- **Expense Rate:** expenses divided by income, displayed directly below Highest Monthly Savings.
- **Payment usage:** UPI, Credit Card, Debit Card, and Cash, shown as shares of expense amount.

The report keeps the four requested KPIs at the top. All dashboard currency amounts use K notation. The source data retains full precision. Savings allocations do not add a second expense charge.

## Monthly results:

| Month | Income | Expenses | Savings |
| --- | ---: | ---: | ---: |
| January | ₹33K | ₹21.5K | ₹11.5K |
| February | ₹33K | ₹21.2K | ₹11.8K |
| March | ₹33K | ₹23.1K | ₹9.9K |
| April | ₹33K | ₹22.7K | ₹10.3K |
| May | ₹33K | ₹23.8K | ₹9.2K |
| June | ₹33K | ₹24.1K | ₹8.9K |
| July | ₹33K | ₹24K | ₹9K |
| August | ₹33K | ₹23.7K | ₹9.3K |
| September | ₹33K | ₹23.4K | ₹9.6K |
| October | ₹33K | ₹27.9K | ₹5.1K |
| November | ₹33K | ₹22.1K | ₹10.9K |
| December | ₹37K | ₹30K | ₹7K |
| **Total** | **₹400K** | **₹287.5K** | **₹112.5K** |

## Savings allocation:

| Category | Amount | Share |
| --- | ---: | ---: |
| Emergency Fund | ₹45K | 40% |
| Mutual Funds | ₹39.4K | 35% |
| Fixed Deposit | ₹28.1K | 25% |

These are fictional allocations of the sample cash surplus, not investment returns or recommended portfolio weights. Each month's three allocations sum exactly to that month's income minus expenses.

## Expense rate and payment usage:

The full-year **Expense Rate is 71.9%**. It is total expenses divided by total income for the selected months. It complements the 28.1% Saving Rate.

| Payment method | Expense amount | Share of expenses |
| --- | ---: | ---: |
| UPI | ₹186K | 64.7% |
| Credit Card | ₹50K | 17.4% |
| Debit Card | ₹30.9K | 10.8% |
| Cash | ₹20.6K | 7.2% |

Payment usage measures spending value, not transaction count. Shares respond to the month filter. Display values are rounded; rounded shares may not sum to exactly 100%. The underlying amounts reconcile exactly to total expenses.

## Findings:

1. **Housing is the largest expense category:** ₹120K, representing 41.7% of annual spending.
2. **December has the highest expenses:** ₹30K.
3. **February has the highest savings:** ₹11.8K.
4. **October has the lowest savings:** ₹5.1K, following expenses of ₹27.9K against income of ₹33K.

All findings describe the included fictional dataset. 

## Project files:

| Location | Purpose |
| --- | --- |
| `data/Personal_Expenses_2025.xlsx` | Formatted source tables and a formula-based summary |
| `data/Expenses.csv` | 363 expense transactions |
| `data/Income.csv` | 12 monthly income totals |
| `data/Categories.csv` | Eight expense category names and IDs |
| `data/Savings.csv` | 36 monthly savings allocations |
| `sql/01_setup_and_load.sql` | SQL Server database, tables, constraints, and sample load |
| `sql/02_reporting_views.sql` | The five reporting views used by Power BI |
| `sql/03_analysis.sql` | Focused analytical queries and reconciliations |
| `power-bi/Personal_Expenses.pbix` | Entry point to the native Power BI project |
| `power-bi/Personal_Expenses.Report/` | Report page, visuals, interactions, and theme |
| `power-bi/Personal_Expenses.SemanticModel/` | Model, Power Query expressions, relationships, and measures |
| `power-bi/DAX_Measures.dax` | Readable DAX measure definitions |
| `power-bi/power-query/` | Readable copies of the model source queries |
| `power-bi/SETUP.md` | Opening, refreshing, and connecting instructions |
| `images/dashboard_preview.png` | Dashboard design preview |
| `images/dashboard_background.png` | Text-free background used by the native report |


Expense categories are Housing, Groceries, Transport, Utilities, Healthcare, Dining Out, Shopping, and Leisure. PaymentMethod is the only additional expense field needed for the payment-usage chart. No account numbers, personal names, merchant details, or unrelated attributes are included.

## Skills demonstrated:

| Tool | Work demonstrated |
| --- | --- |
| Excel | Named tables, typed dates and numbers, data validation, SUMIFS summaries, payment-method validation, and savings reconciliation |
| SQL Server 2022 | Primary and foreign keys, checks, repeatable sample loading, views, CTEs, aggregation, joins, and ranking |
| Power BI | Power Query parameters, explicit measures, monthly filtering, chronological chart sorting, category and payment composition, numeric K formatting, and a focused report layout |

The model uses DimMonth to filter Expenses, Income, and Savings. DimCategory filters Expenses. Income and savings allocations are kept at their own grains, so joining expense transactions cannot multiply their values. Chart clicks do not filter other overview visuals; the month selector controls the page.

## Open the project:


1. Open `power-bi/Personal_Expenses.pbix` in the current Power BI Desktop for Windows.
2. Keep `SourceMode` set to `Sample` and select **Home → Refresh**.
3. Inspect the four KPIs and month filter.

Detailed instructions for Excel and SQL Server connections are in [SETUP.md](power-bi/SETUP.md).

## Source modes and validation:

- **Sample** loads the embedded fictional dataset.
- **Excel** reads the four named tables from the supplied workbook.
- **SQLServer** reads the reporting views in `PersonalFinance2025`.

The SQL scripts seed the same sample values as Excel. Later Excel edits do not automatically synchronize into SQL Server. To use updated data in SQL mode, update the corresponding SQL tables and refresh the report. Savings allocations must continue to reconcile to monthly cash surplus.


