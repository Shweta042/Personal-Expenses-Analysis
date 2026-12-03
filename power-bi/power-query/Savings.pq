let
    SampleCsv = Csv.Document(Binary.FromText("TW9udGhTdGFydCxTYXZpbmdDYXRlZ29yeSxBbW91bnRJTlIKMjAyNS0wMS0wMSxFbWVyZ2VuY3kgRnVuZCw0NjAwCjIwMjUtMDEtMDEsTXV0dWFsIEZ1bmRzLDQwMjUKMjAyNS0wMS0wMSxGaXhlZCBEZXBvc2l0LDI4NzUKMjAyNS0wMi0wMSxFbWVyZ2VuY3kgRnVuZCw0NzIwCjIwMjUtMDItMDEsTXV0dWFsIEZ1bmRzLDQxMzAKMjAyNS0wMi0wMSxGaXhlZCBEZXBvc2l0LDI5NTAKMjAyNS0wMy0wMSxFbWVyZ2VuY3kgRnVuZCwzOTYwCjIwMjUtMDMtMDEsTXV0dWFsIEZ1bmRzLDM0NjUKMjAyNS0wMy0wMSxGaXhlZCBEZXBvc2l0LDI0NzUKMjAyNS0wNC0wMSxFbWVyZ2VuY3kgRnVuZCw0MTIwCjIwMjUtMDQtMDEsTXV0dWFsIEZ1bmRzLDM2MDUKMjAyNS0wNC0wMSxGaXhlZCBEZXBvc2l0LDI1NzUKMjAyNS0wNS0wMSxFbWVyZ2VuY3kgRnVuZCwzNjgwCjIwMjUtMDUtMDEsTXV0dWFsIEZ1bmRzLDMyMjAKMjAyNS0wNS0wMSxGaXhlZCBEZXBvc2l0LDIzMDAKMjAyNS0wNi0wMSxFbWVyZ2VuY3kgRnVuZCwzNTYwCjIwMjUtMDYtMDEsTXV0dWFsIEZ1bmRzLDMxMTUKMjAyNS0wNi0wMSxGaXhlZCBEZXBvc2l0LDIyMjUKMjAyNS0wNy0wMSxFbWVyZ2VuY3kgRnVuZCwzNjAwCjIwMjUtMDctMDEsTXV0dWFsIEZ1bmRzLDMxNTAKMjAyNS0wNy0wMSxGaXhlZCBEZXBvc2l0LDIyNTAKMjAyNS0wOC0wMSxFbWVyZ2VuY3kgRnVuZCwzNzIwCjIwMjUtMDgtMDEsTXV0dWFsIEZ1bmRzLDMyNTUKMjAyNS0wOC0wMSxGaXhlZCBEZXBvc2l0LDIzMjUKMjAyNS0wOS0wMSxFbWVyZ2VuY3kgRnVuZCwzODQwCjIwMjUtMDktMDEsTXV0dWFsIEZ1bmRzLDMzNjAKMjAyNS0wOS0wMSxGaXhlZCBEZXBvc2l0LDI0MDAKMjAyNS0xMC0wMSxFbWVyZ2VuY3kgRnVuZCwyMDQwCjIwMjUtMTAtMDEsTXV0dWFsIEZ1bmRzLDE3ODUKMjAyNS0xMC0wMSxGaXhlZCBEZXBvc2l0LDEyNzUKMjAyNS0xMS0wMSxFbWVyZ2VuY3kgRnVuZCw0MzYwCjIwMjUtMTEtMDEsTXV0dWFsIEZ1bmRzLDM4MTUKMjAyNS0xMS0wMSxGaXhlZCBEZXBvc2l0LDI3MjUKMjAyNS0xMi0wMSxFbWVyZ2VuY3kgRnVuZCwyODAwCjIwMjUtMTItMDEsTXV0dWFsIEZ1bmRzLDI0NTAKMjAyNS0xMi0wMSxGaXhlZCBEZXBvc2l0LDE3NTAK", BinaryEncoding.Base64), [Delimiter=",", Columns=3, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Sample = Table.PromoteHeaders(SampleCsv, [PromoteAllScalars=true]),
    Source = if SourceMode = "Sample" then Sample
        else if SourceMode = "Excel" then Excel.Workbook(File.Contents(ExcelPath), null, true){[Item="Savings", Kind="Table"]}[Data]
        else if SourceMode = "SQLServer" then Sql.Database(SQLServer, SQLDatabase){[Schema="dbo", Item="vw_Savings"]}[Data]
        else error "SourceMode must be Sample, Excel, or SQLServer.",
    Selected = Table.SelectColumns(Source, {"MonthStart", "SavingCategory", "AmountINR"}),
    Typed = Table.TransformColumnTypes(Selected, {{"MonthStart", type date}, {"SavingCategory", type text}, {"AmountINR", Currency.Type}}, "en-US"),
    RequiredValues = if Table.RowCount(Table.SelectRows(Typed, each [MonthStart] = null or [SavingCategory] = null or Text.Trim([SavingCategory]) = "" or [AmountINR] = null or [AmountINR] < 0)) > 0 then error "Savings: month, category and nonnegative allocation amounts are required." else Typed,
    MonthStarts = if Table.RowCount(Table.SelectRows(RequiredValues, each [MonthStart] <> Date.StartOfMonth([MonthStart]))) > 0 then error "Savings: MonthStart must be the first day of its month." else RequiredValues,
    UniqueSavings = if Table.RowCount(Table.Distinct(MonthStarts, {"MonthStart", "SavingCategory"})) <> Table.RowCount(MonthStarts) then error "Savings: each month/category combination must be unique." else MonthStarts,
    ValidMonths = if not List.IsEmpty(List.Difference(List.Distinct(UniqueSavings[MonthStart]), Income[MonthStart])) or not List.IsEmpty(List.Difference(Income[MonthStart], List.Distinct(UniqueSavings[MonthStart]))) then error "Savings: provide allocations for every income month, and no other month." else UniqueSavings,
    ExpenseMonthly = Table.Group(Expenses, {"MonthStart"}, {{"ExpensesINR", each List.Sum([AmountINR]), Currency.Type}}),
    IncomeExpenseJoin = Table.NestedJoin(Income, {"MonthStart"}, ExpenseMonthly, {"MonthStart"}, "ExpenseRows", JoinKind.LeftOuter),
    IncomeExpenses = Table.ExpandTableColumn(IncomeExpenseJoin, "ExpenseRows", {"ExpensesINR"}, {"ExpensesINR"}),
    ZeroExpenses = Table.ReplaceValue(IncomeExpenses, null, 0, Replacer.ReplaceValue, {"ExpensesINR"}),
    ExpectedSavings = Table.AddColumn(ZeroExpenses, "ExpectedINR", each [IncomeINR] - [ExpensesINR], Currency.Type),
    AllocatedMonthly = Table.Group(ValidMonths, {"MonthStart"}, {{"AllocatedINR", each List.Sum([AmountINR]), Currency.Type}}),
    ReconcileJoin = Table.NestedJoin(ExpectedSavings, {"MonthStart"}, AllocatedMonthly, {"MonthStart"}, "SavingRows", JoinKind.LeftOuter),
    Reconcile = Table.ExpandTableColumn(ReconcileJoin, "SavingRows", {"AllocatedINR"}, {"AllocatedINR"}),
    Validated = if Table.RowCount(Table.SelectRows(Reconcile, each [AllocatedINR] = null or Number.Abs([AllocatedINR] - [ExpectedINR]) > 0.005)) > 0 then error "Savings: monthly category allocations must equal income minus expenses (to the nearest paisa)." else ValidMonths
in
    Validated
