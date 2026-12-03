/* Personal Finance Dashboard | SQL Server 2022
FICTIONAL SAMPLE DATA. Month-aligned inclusive date scope.
Total savings = income - expenses. Savings categories allocate that surplus;
they are not extra expenses. Aggregate each fact before joining it.
*/
USE PersonalFinance2025;
GO
SET NOCOUNT ON;
DECLARE @StartMonth date='20250101';
DECLARE @EndMonth date='20251201';
IF DAY(@StartMonth)<>1 OR DAY(@EndMonth)<>1 OR @StartMonth>@EndMonth
    THROW 50010,'Use first-of-month dates and a valid inclusive date range.',1;

-- 1. Income, expenses, savings, saving rate and expense rate.
WITH E AS (
    SELECT COALESCE(SUM(AmountINR),0) AS ExpensesINR FROM dbo.vw_Expenses
    WHERE MonthStart BETWEEN @StartMonth AND @EndMonth
), I AS (
    SELECT SUM(IncomeINR) AS IncomeINR FROM dbo.vw_Income
    WHERE MonthStart BETWEEN @StartMonth AND @EndMonth
)
SELECT I.IncomeINR,E.ExpensesINR,I.IncomeINR-E.ExpensesINR AS TotalSavingsINR,
       ROUND(100.0*(I.IncomeINR-E.ExpensesINR)/NULLIF(I.IncomeINR,0),3) AS SavingRatePct,
       ROUND(100.0*E.ExpensesINR/NULLIF(I.IncomeINR,0),3) AS ExpenseRatePct
FROM E CROSS JOIN I;

-- 2. Monthly spending, savings, and allocation reconciliation.
WITH E AS (
    SELECT MonthStart,SUM(AmountINR) AS ExpensesINR FROM dbo.vw_Expenses
    WHERE MonthStart BETWEEN @StartMonth AND @EndMonth GROUP BY MonthStart
), S AS (
    SELECT MonthStart,SUM(AmountINR) AS AllocatedSavingsINR FROM dbo.vw_Savings
    WHERE MonthStart BETWEEN @StartMonth AND @EndMonth GROUP BY MonthStart
)
SELECT M.MonthStart,M.MonthLabel,I.IncomeINR,COALESCE(E.ExpensesINR,0) AS ExpensesINR,
       I.IncomeINR-COALESCE(E.ExpensesINR,0) AS TotalSavingsINR,
       ROUND(100.0*(I.IncomeINR-COALESCE(E.ExpensesINR,0))/NULLIF(I.IncomeINR,0),3) AS SavingRatePct,
       S.AllocatedSavingsINR,
       S.AllocatedSavingsINR-(I.IncomeINR-COALESCE(E.ExpensesINR,0)) AS AllocationDifferenceINR
FROM dbo.vw_Months M
LEFT JOIN E ON M.MonthStart=E.MonthStart
LEFT JOIN dbo.vw_Income I ON M.MonthStart=I.MonthStart
LEFT JOIN S ON M.MonthStart=S.MonthStart
WHERE M.MonthStart BETWEEN @StartMonth AND @EndMonth ORDER BY M.MonthStart;

-- 3. Necessary expense categories, including zero-spend categories.
WITH E AS (
    SELECT CategoryID,SUM(AmountINR) AS ExpensesINR FROM dbo.vw_Expenses
    WHERE MonthStart BETWEEN @StartMonth AND @EndMonth GROUP BY CategoryID
)
SELECT C.Category,COALESCE(E.ExpensesINR,0) AS ExpensesINR,
       ROUND(100.0*COALESCE(E.ExpensesINR,0)/NULLIF(SUM(COALESCE(E.ExpensesINR,0)) OVER (),0),2) AS ExpenseSharePct
FROM dbo.vw_Categories C LEFT JOIN E ON C.CategoryID=E.CategoryID
ORDER BY COALESCE(E.ExpensesINR,0) DESC,C.CategoryID;

-- 4. Total savings by category. The sample's 40/35/25 split is illustrative.
SELECT SavingCategory,SUM(AmountINR) AS SavingsINR,
       ROUND(100.0*SUM(AmountINR)/NULLIF(SUM(SUM(AmountINR)) OVER (),0),2) AS SavingsSharePct
FROM dbo.vw_Savings WHERE MonthStart BETWEEN @StartMonth AND @EndMonth
GROUP BY SavingCategory ORDER BY SavingsINR DESC,SavingCategory;

-- 5. Highest-expense and highest-saving months; preserve all ties.
WITH E AS (
    SELECT MonthStart,SUM(AmountINR) AS ExpensesINR FROM dbo.vw_Expenses
    WHERE MonthStart BETWEEN @StartMonth AND @EndMonth GROUP BY MonthStart
), Monthly AS (
    SELECT I.MonthStart,COALESCE(E.ExpensesINR,0) AS ExpensesINR,
           I.IncomeINR-COALESCE(E.ExpensesINR,0) AS SavingsINR
    FROM dbo.vw_Income I LEFT JOIN E ON I.MonthStart=E.MonthStart
    WHERE I.MonthStart BETWEEN @StartMonth AND @EndMonth
), Ranked AS (
    SELECT *,DENSE_RANK() OVER (ORDER BY ExpensesINR DESC) AS ExpenseRank,
             DENSE_RANK() OVER (ORDER BY SavingsINR DESC) AS SavingsRank
    FROM Monthly
)
SELECT 'Highest monthly expenses' AS Insight,MonthStart,ExpensesINR AS AmountINR FROM Ranked WHERE ExpenseRank=1
UNION ALL
SELECT 'Highest monthly savings',MonthStart,SavingsINR FROM Ranked WHERE SavingsRank=1
ORDER BY Insight,MonthStart;

-- 6. Payment-method usage is share of EXPENSE AMOUNT, not transaction count.
-- The same selected-month filter applies to the numerator and denominator.
SELECT PaymentMethod,SUM(AmountINR) AS ExpensesINR,
       ROUND(100.0*SUM(AmountINR)/NULLIF(SUM(SUM(AmountINR)) OVER (),0),3) AS ExpenseSharePct
FROM dbo.vw_Expenses
WHERE MonthStart BETWEEN @StartMonth AND @EndMonth
GROUP BY PaymentMethod
ORDER BY ExpensesINR DESC,PaymentMethod;
GO
