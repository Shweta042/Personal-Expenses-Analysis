/* Personal Finance Dashboard | SQL Server 2022
Run after 01_setup_and_load.sql. Keep facts separate until aggregation.
Savings allocations are already part of income minus expenses. Never add
Savings to Expenses or join raw Expenses directly to monthly Income.
*/
USE PersonalFinance2025;
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER VIEW dbo.vw_Expenses
AS
    SELECT ExpenseID,ExpenseDate,
           DATEFROMPARTS(YEAR(ExpenseDate),MONTH(ExpenseDate),1) AS MonthStart,
           CategoryID,AmountINR,PaymentMethod
    FROM dbo.Expenses;
GO
CREATE OR ALTER VIEW dbo.vw_Income
AS
    SELECT MonthStart,IncomeINR FROM dbo.Income;
GO
CREATE OR ALTER VIEW dbo.vw_Categories
AS
    SELECT CategoryID,Category FROM dbo.Categories;
GO
CREATE OR ALTER VIEW dbo.vw_Savings
AS
    SELECT MonthStart,SavingCategory,AmountINR FROM dbo.Savings;
GO
CREATE OR ALTER VIEW dbo.vw_Months
AS
    WITH SourceMonths AS (
        SELECT DATEFROMPARTS(YEAR(ExpenseDate),MONTH(ExpenseDate),1) AS MonthStart FROM dbo.Expenses
        UNION SELECT MonthStart FROM dbo.Income
        UNION SELECT MonthStart FROM dbo.Savings
    )
    SELECT MonthStart,
           CONCAT(CHOOSE(MONTH(MonthStart),'Jan','Feb','Mar','Apr','May','Jun',
                         'Jul','Aug','Sep','Oct','Nov','Dec'),' ',YEAR(MonthStart)) AS MonthLabel,
           MONTH(MonthStart) AS MonthNumber,YEAR(MonthStart) AS [Year]
    FROM SourceMonths;
GO
