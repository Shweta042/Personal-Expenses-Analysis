let
    SampleCsv = Csv.Document(Binary.FromText("Q2F0ZWdvcnlJRCxDYXRlZ29yeQoxLEhvdXNpbmcKMixHcm9jZXJpZXMKMyxUcmFuc3BvcnQKNCxVdGlsaXRpZXMKNSxIZWFsdGhjYXJlCjYsRGluaW5nIE91dAo3LFNob3BwaW5nCjgsTGVpc3VyZQo=", BinaryEncoding.Base64), [Delimiter=",", Columns=2, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Sample = Table.PromoteHeaders(SampleCsv, [PromoteAllScalars=true]),
    Source = if SourceMode = "Sample" then Sample
        else if SourceMode = "Excel" then Excel.Workbook(File.Contents(ExcelPath), null, true){[Item="Categories", Kind="Table"]}[Data]
        else if SourceMode = "SQLServer" then Sql.Database(SQLServer, SQLDatabase){[Schema="dbo", Item="vw_Categories"]}[Data]
        else error "SourceMode must be Sample, Excel, or SQLServer.",
    Selected = Table.SelectColumns(Source, {"CategoryID", "Category"}),
    Typed = Table.TransformColumnTypes(Selected, {{"CategoryID", Int64.Type}, {"Category", type text}}, "en-US"),
    RequiredValues = if Table.RowCount(Table.SelectRows(Typed, each [CategoryID] = null or [Category] = null or Text.Trim([Category]) = "")) > 0 then error "Categories: ID and category name are required." else Typed,
    Validated = if Table.IsEmpty(RequiredValues) or Table.RowCount(Table.Distinct(RequiredValues, {"CategoryID"})) <> Table.RowCount(RequiredValues) or Table.RowCount(Table.Distinct(RequiredValues, {"Category"})) <> Table.RowCount(RequiredValues) then error "Categories: a nonempty list with unique IDs and names is required." else RequiredValues
in
    Validated
