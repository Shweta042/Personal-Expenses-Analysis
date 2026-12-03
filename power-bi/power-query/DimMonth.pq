let
    FactDates = List.RemoveNulls(List.Combine({Expenses[MonthStart], Income[MonthStart], Savings[MonthStart]})),
    StartMonth = if List.IsEmpty(FactDates) then error "At least one source month is required." else List.Min(FactDates),
    EndMonth = List.Max(FactDates),
    MonthList = List.Generate(() => StartMonth, each _ <= EndMonth, each Date.AddMonths(_, 1)),
    Base = Table.FromList(MonthList, Splitter.SplitByNothing(), {"MonthStart"}),
    WithLabel = Table.AddColumn(Base, "MonthLabel", each Date.ToText([MonthStart], "MMM yyyy", "en-US"), type text),
    WithNumber = Table.AddColumn(WithLabel, "MonthNumber", each Date.Month([MonthStart]), Int64.Type),
    WithYear = Table.AddColumn(WithNumber, "Year", each Date.Year([MonthStart]), Int64.Type),
    Source = if SourceMode = "SQLServer" then Sql.Database(SQLServer, SQLDatabase){[Schema="dbo", Item="vw_Months"]}[Data] else WithYear,
    Selected = Table.SelectColumns(Source, {"MonthStart", "MonthLabel", "MonthNumber", "Year"}),
    Typed = Table.TransformColumnTypes(Selected, {{"MonthStart", type date}, {"MonthLabel", type text}, {"MonthNumber", Int64.Type}, {"Year", Int64.Type}}, "en-US"),
    WithShortName = Table.AddColumn(Typed, "MonthShort", each Date.ToText([MonthStart], "MMM", "en-US"), type text),
    Sorted = Table.Sort(WithShortName, {{"MonthStart", Order.Ascending}})
in
    Sorted
