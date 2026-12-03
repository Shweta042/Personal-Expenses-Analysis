# Power BI setup

## Open the sample

Use the current standard Power BI Desktop for Windows. Extract the entire ZIP to a short local path and keep the PBIP, Report, and SemanticModel items together under `power-bi`.

Open `Personal_Expenses.pbip`, leave `SourceMode = Sample`, and choose **Home → Refresh**. The first refresh loads the embedded sample because this project contains model definitions without a cached dataset.

If your Desktop release asks you to enable project/PBIR support, follow its corresponding option under **File → Options and settings → Options → Preview features**, restart Desktop, and reopen the project. Use the current standard Desktop release for the supplied native report definitions.

## Expected results

The dashboard uses a light background, white cards, colorful series, and the centered heading **Personal Expense Dashboard**. K means thousands of INR. Currency formatting changes the display while preserving the original numeric values.

With all months selected, the four main cards should show:

| KPI | Expected |
| --- | ---: |
| Total Income | ₹400K |
| Total Expenses | ₹287.5K |
| Total Savings | ₹112.5K |
| Saving Rate | 28.1% |

Highest Monthly Expenses is **₹30K in December**. Highest Monthly Savings is **₹11.8K in February**. Expense Rate is **71.9%**, displayed beneath it.

Select **Oct 2025**. The cards should show income **₹33K**, expenses **₹27.9K**, savings **₹5.1K**, saving rate **15.5%**, and expense rate **84.5%** (before rounding: 15.4545% and 84.5455%). Savings allocations should total ₹5.1K: Emergency Fund ₹2K, Mutual Funds ₹1.8K, and Fixed Deposit ₹1.3K.

Clear the month filter to return to the full year. The chart axes are fixed to chronological January–December 2025 data through the report's year filter.

## Read from Excel

1. Open **Transform data → Manage parameters**.
2. Set `SourceMode = Excel`.
3. Set `ExcelPath` to the full path of `data/Personal_Expenses_2025.xlsx` on your computer.
4. Select **Close & Apply**, then **Refresh**.

The model reads Excel Tables, using these exact table names and columns:

| Table | Columns |
| --- | --- |
| Expenses | ExpenseID, ExpenseDate, CategoryID, AmountINR, PaymentMethod |
| Income | MonthStart, IncomeINR |
| Categories | CategoryID, Category |
| Savings | MonthStart, SavingCategory, AmountINR |

PaymentMethod must be exactly `UPI`, `Credit Card`, `Debit Card`, or `Cash`. Payment usage is the share of selected-period expense amount, not transaction count.

Keep dates as dates and amounts as numbers. Add records inside the corresponding named tables. Use unique expense IDs, unique category IDs, one income row per month, and one savings row per month/category. MonthStart must be the first day of the month. Expenses must be positive; income and savings allocations must be nonnegative.

Savings allocations distribute the month's income minus expenses. If an expense or income changes, adjust that month's savings allocation before refreshing. The Excel Summary includes a savings-allocation reconciliation; zero means the annual allocation matches cash surplus. The source queries also check monthly consistency.

Save the workbook before refreshing Power BI. The Summary is scoped to 2025; extend its month rows and update the report year filter if you later use a different period.

## Connect SQL Server 2022

Connect to your SQL Server 2022 instance in SQL Server Management Studio, then run these scripts in order:

1. `sql/01_setup_and_load.sql`
2. `sql/02_reporting_views.sql`
3. `sql/03_analysis.sql`

The database for this version is **PersonalFinance2025**. The setup script creates it when absent, subject to your database permissions. Matching seed rows allow safe reruns; conflicting sample keys stop the load. If this is the previous sample version, the script adds PaymentMethod and fills it only for matching sample expense rows; conflicting existing payment methods stop the load. Existing additional rows can change the expected totals, so use a clean sample database for the first review.

Power BI uses these views:

| Model table | SQL view |
| --- | --- |
| Expenses | dbo.vw_Expenses |
| Income | dbo.vw_Income |
| Savings | dbo.vw_Savings |
| DimCategory | dbo.vw_Categories |
| DimMonth | dbo.vw_Months |

In Power BI's Manage parameters dialog set:

| Parameter | Value |
| --- | --- |
| SourceMode | SQLServer |
| SQLServer | Your instance name, for example localhost or localhost\SQLEXPRESS |
| SQLDatabase | PersonalFinance2025 |

Choose **Close & Apply**, enter your appropriate database credentials, and refresh. Credentials are not included in the project. The model uses Import mode, so database changes appear after a refresh.

The SQL scripts seed the same fictional values supplied in Excel and CSV. They do not read later Excel edits automatically. Keep expense, income, and savings facts separate, aggregate at the required grain, and then join results to avoid multiplying amounts.

## Save a PBIX

After refresh and visual inspection, choose **File → Save as → Power BI file (.pbix)**. This creates a single report file containing imported data. Keep the PBIP folder for editable project source.

Microsoft documents PBIP/PBIX conversion through Power BI Desktop: [Power BI Desktop projects](https://learn.microsoft.com/en-us/power-bi/developer/projects/projects-overview).

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Empty visuals on first open | Refresh with SourceMode = Sample. |
| Report or model folder cannot be found | Extract all files and retain their relative folder structure. |
| Excel file or table not found | Check ExcelPath, the four table names, and column headers. |
| Savings allocation refresh error | Check each month's allocation against income minus expenses. |
| SQL connection fails | Check server name, credentials, PersonalFinance2025, and the five reporting views. |
| Unexpected totals | Clear the month filter and check for additional or changed source records. |

## Validation limits

Source data, Excel formulas, file consistency, native visual bindings, and report-definition schemas have been checked during authoring. Power Query/DAX execution in Power BI Desktop, native Desktop rendering, and SQL Server execution have not been run here. The PNG is a design preview.
