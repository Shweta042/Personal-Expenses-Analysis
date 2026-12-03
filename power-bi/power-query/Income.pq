let
    SampleCsv = Csv.Document(Binary.FromText("TW9udGhTdGFydCxJbmNvbWVJTlIKMjAyNS0wMS0wMSwzMzAwMAoyMDI1LTAyLTAxLDMzMDAwCjIwMjUtMDMtMDEsMzMwMDAKMjAyNS0wNC0wMSwzMzAwMAoyMDI1LTA1LTAxLDMzMDAwCjIwMjUtMDYtMDEsMzMwMDAKMjAyNS0wNy0wMSwzMzAwMAoyMDI1LTA4LTAxLDMzMDAwCjIwMjUtMDktMDEsMzMwMDAKMjAyNS0xMC0wMSwzMzAwMAoyMDI1LTExLTAxLDMzMDAwCjIwMjUtMTItMDEsMzcwMDAK", BinaryEncoding.Base64), [Delimiter=",", Columns=2, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Sample = Table.PromoteHeaders(SampleCsv, [PromoteAllScalars=true]),
    Source = if SourceMode = "Sample" then Sample
        else if SourceMode = "Excel" then Excel.Workbook(File.Contents(ExcelPath), null, true){[Item="Income", Kind="Table"]}[Data]
        else if SourceMode = "SQLServer" then Sql.Database(SQLServer, SQLDatabase){[Schema="dbo", Item="vw_Income"]}[Data]
        else error "SourceMode must be Sample, Excel, or SQLServer.",
    Selected = Table.SelectColumns(Source, {"MonthStart", "IncomeINR"}),
    Typed = Table.TransformColumnTypes(Selected, {{"MonthStart", type date}, {"IncomeINR", Currency.Type}}, "en-US"),
    RequiredValues = if Table.RowCount(Table.SelectRows(Typed, each [MonthStart] = null or [IncomeINR] = null or [IncomeINR] < 0)) > 0 then error "Income: month and nonnegative income are required." else Typed,
    MonthStarts = if Table.RowCount(Table.SelectRows(RequiredValues, each [MonthStart] <> Date.StartOfMonth([MonthStart]))) > 0 then error "Income: MonthStart must be the first day of its month." else RequiredValues,
    UniqueMonths = if Table.RowCount(Table.Distinct(MonthStarts, {"MonthStart"})) <> Table.RowCount(MonthStarts) then error "Income: only one row per month is allowed." else MonthStarts,
    Validated = if not List.IsEmpty(List.Difference(List.Distinct(Expenses[MonthStart]), UniqueMonths[MonthStart])) then error "Income: every expense month needs an income row; use zero for known zero income." else UniqueMonths
in
    Validated
