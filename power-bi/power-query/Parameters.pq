// Each block defines a separate Power Query parameter already supplied in the PBIP.

SourceMode = "Sample" meta [IsParameterQuery=true, IsParameterQueryRequired=true, Type="Text", List={"Sample", "Excel", "SQLServer"}, DefaultValue="Sample"]

ExcelPath = "C:\Personal-Expense-Analytics\data\Personal_Expenses_2025.xlsx" meta [IsParameterQuery=true, IsParameterQueryRequired=true, Type="Text"]

SQLServer = "localhost" meta [IsParameterQuery=true, IsParameterQueryRequired=true, Type="Text"]

SQLDatabase = "PersonalFinance2025" meta [IsParameterQuery=true, IsParameterQueryRequired=true, Type="Text"]
