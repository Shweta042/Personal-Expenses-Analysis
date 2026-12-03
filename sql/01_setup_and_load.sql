/*
Personal Finance Dashboard | SQL Server 2022
FICTIONAL SAMPLE DATA — January–December 2025; INR.
Annual income 400000; expenses 287500; savings 112500.

Run first in SQL Server Management Studio. Database: PersonalFinance2025.
Only missing sample keys are inserted. Matching reruns are a no-op.
Existing non-null values are never overwritten, and no rows are deleted.
Conflicting sample keys stop the load. Additional user rows are retained;
use a clean database for exact sample totals.

Payment-method upgrade: if an earlier version of this sample exists, the
script adds PaymentMethod, then fills only NULL methods on matching sample
rows. Existing methods are kept. Non-sample rows must have valid methods
before the load can finish. Schema preparation commits separately from
the seed transaction so SQL Server can compile the new-column references.
If the seed transaction fails, the new nullable column can remain, but
seed data changes are rolled back.

Savings are illustrative allocations of income minus expenses, not extra
expenses or investment returns. Payment usage means expense AMOUNT share.
Database-creation permission is needed on the first run.
*/
USE master;
GO
IF DB_ID(N'PersonalFinance2025') IS NULL
    EXEC(N'CREATE DATABASE PersonalFinance2025;');
GO
USE PersonalFinance2025;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    IF OBJECT_ID(N'dbo.Categories',N'U') IS NULL
        CREATE TABLE dbo.Categories (
            CategoryID tinyint NOT NULL CONSTRAINT PK_Categories PRIMARY KEY,
            Category nvarchar(40) NOT NULL CONSTRAINT UQ_Categories_Category UNIQUE
        );
    IF OBJECT_ID(N'dbo.Expenses',N'U') IS NULL
        CREATE TABLE dbo.Expenses (
            ExpenseID varchar(10) NOT NULL CONSTRAINT PK_Expenses PRIMARY KEY,
            ExpenseDate date NOT NULL,
            CategoryID tinyint NOT NULL,
            AmountINR decimal(12,2) NOT NULL,
            PaymentMethod varchar(12) NOT NULL,
            CONSTRAINT CK_Expenses_Amount CHECK (AmountINR > 0),
            CONSTRAINT CK_Expenses_PaymentMethod CHECK (PaymentMethod IN ('UPI','Credit Card','Debit Card','Cash')),
            CONSTRAINT FK_Expenses_Categories FOREIGN KEY (CategoryID) REFERENCES dbo.Categories(CategoryID)
        );
    IF COL_LENGTH(N'dbo.Expenses',N'PaymentMethod') IS NULL
        EXEC(N'ALTER TABLE dbo.Expenses ADD PaymentMethod varchar(12) NULL;');
    IF OBJECT_ID(N'dbo.Income',N'U') IS NULL
        CREATE TABLE dbo.Income (
            MonthStart date NOT NULL CONSTRAINT PK_Income PRIMARY KEY,
            IncomeINR decimal(12,2) NOT NULL,
            CONSTRAINT CK_Income_MonthStart CHECK (DAY(MonthStart)=1),
            CONSTRAINT CK_Income_Amount CHECK (IncomeINR>=0)
        );
    IF OBJECT_ID(N'dbo.Savings',N'U') IS NULL
        CREATE TABLE dbo.Savings (
            MonthStart date NOT NULL,
            SavingCategory nvarchar(40) NOT NULL,
            AmountINR decimal(12,2) NOT NULL,
            CONSTRAINT PK_Savings PRIMARY KEY (MonthStart,SavingCategory),
            CONSTRAINT CK_Savings_MonthStart CHECK (DAY(MonthStart)=1),
            CONSTRAINT CK_Savings_Category CHECK (LEN(LTRIM(RTRIM(SavingCategory)))>0),
            CONSTRAINT CK_Savings_Amount CHECK (AmountINR>=0),
            CONSTRAINT FK_Savings_Income FOREIGN KEY (MonthStart) REFERENCES dbo.Income(MonthStart)
        );
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
-- New-column references below compile after the schema-preparation batch.
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @SeedCategories TABLE (CategoryID tinyint PRIMARY KEY,Category nvarchar(40));
    DECLARE @SeedExpenses TABLE (ExpenseID varchar(10) PRIMARY KEY,ExpenseDate date,CategoryID tinyint,AmountINR decimal(12,2),PaymentMethod varchar(12));
    DECLARE @SeedIncome TABLE (MonthStart date PRIMARY KEY,IncomeINR decimal(12,2));
    DECLARE @SeedSavings TABLE (MonthStart date,SavingCategory nvarchar(40),AmountINR decimal(12,2),PRIMARY KEY (MonthStart,SavingCategory));

    INSERT INTO @SeedCategories (CategoryID, Category)
    VALUES
        (1, N'Housing'),
        (2, N'Groceries'),
        (3, N'Transport'),
        (4, N'Utilities'),
        (5, N'Healthcare'),
        (6, N'Dining Out'),
        (7, N'Shopping'),
        (8, N'Leisure');

    INSERT INTO @SeedExpenses (ExpenseID, ExpenseDate, CategoryID, AmountINR, PaymentMethod)
    VALUES
        (N'E0001', N'2025-01-02', 2, 563, N'Debit Card'),
        (N'E0002', N'2025-01-02', 3, 186, N'UPI'),
        (N'E0003', N'2025-01-02', 6, 202, N'UPI'),
        (N'E0004', N'2025-01-03', 1, 10000, N'UPI'),
        (N'E0005', N'2025-01-03', 3, 188, N'UPI'),
        (N'E0006', N'2025-01-04', 3, 194, N'UPI'),
        (N'E0007', N'2025-01-04', 6, 204, N'Credit Card'),
        (N'E0008', N'2025-01-05', 4, 815, N'UPI'),
        (N'E0009', N'2025-01-06', 3, 143, N'UPI'),
        (N'E0010', N'2025-01-08', 2, 960, N'UPI'),
        (N'E0011', N'2025-01-09', 3, 110, N'Cash'),
        (N'E0012', N'2025-01-09', 8, 272, N'Debit Card'),
        (N'E0013', N'2025-01-10', 3, 140, N'UPI'),
        (N'E0014', N'2025-01-10', 6, 388, N'Cash'),
        (N'E0015', N'2025-01-12', 4, 535, N'Credit Card'),
        (N'E0016', N'2025-01-13', 3, 153, N'Cash'),
        (N'E0017', N'2025-01-13', 8, 352, N'UPI'),
        (N'E0018', N'2025-01-14', 2, 632, N'UPI'),
        (N'E0019', N'2025-01-15', 8, 276, N'Cash'),
        (N'E0020', N'2025-01-17', 5, 700, N'Debit Card'),
        (N'E0021', N'2025-01-18', 6, 408, N'Credit Card'),
        (N'E0022', N'2025-01-20', 2, 743, N'Cash'),
        (N'E0023', N'2025-01-20', 4, 450, N'UPI'),
        (N'E0024', N'2025-01-20', 7, 738, N'Credit Card'),
        (N'E0025', N'2025-01-23', 7, 662, N'Credit Card'),
        (N'E0026', N'2025-01-25', 3, 130, N'Cash'),
        (N'E0027', N'2025-01-26', 2, 902, N'UPI'),
        (N'E0028', N'2025-01-26', 3, 123, N'Cash'),
        (N'E0029', N'2025-01-27', 6, 198, N'UPI'),
        (N'E0030', N'2025-01-31', 3, 133, N'Cash'),
        (N'E0031', N'2025-02-01', 3, 142, N'Cash'),
        (N'E0032', N'2025-02-02', 2, 819, N'UPI'),
        (N'E0033', N'2025-02-03', 1, 10000, N'UPI'),
        (N'E0034', N'2025-02-05', 4, 649, N'Debit Card'),
        (N'E0035', N'2025-02-05', 6, 294, N'Credit Card'),
        (N'E0036', N'2025-02-07', 3, 175, N'Cash'),
        (N'E0037', N'2025-02-08', 2, 864, N'UPI'),
        (N'E0038', N'2025-02-10', 3, 158, N'UPI'),
        (N'E0039', N'2025-02-11', 6, 341, N'Debit Card'),
        (N'E0040', N'2025-02-12', 4, 635, N'Debit Card'),
        (N'E0041', N'2025-02-13', 6, 325, N'Credit Card'),
        (N'E0042', N'2025-02-14', 2, 871, N'UPI'),
        (N'E0043', N'2025-02-14', 3, 155, N'Cash'),
        (N'E0044', N'2025-02-14', 6, 242, N'UPI'),
        (N'E0045', N'2025-02-17', 7, 706, N'Credit Card'),
        (N'E0046', N'2025-02-19', 3, 172, N'Cash'),
        (N'E0047', N'2025-02-19', 8, 309, N'UPI'),
        (N'E0048', N'2025-02-20', 2, 681, N'Debit Card'),
        (N'E0049', N'2025-02-20', 3, 166, N'UPI'),
        (N'E0050', N'2025-02-20', 4, 516, N'Debit Card'),
        (N'E0051', N'2025-02-21', 3, 156, N'Cash'),
        (N'E0052', N'2025-02-22', 3, 170, N'UPI'),
        (N'E0053', N'2025-02-22', 8, 195, N'Credit Card'),
        (N'E0054', N'2025-02-23', 3, 144, N'UPI'),
        (N'E0055', N'2025-02-24', 3, 162, N'UPI'),
        (N'E0056', N'2025-02-24', 6, 298, N'Cash'),
        (N'E0057', N'2025-02-25', 8, 296, N'Cash'),
        (N'E0058', N'2025-02-26', 2, 765, N'UPI'),
        (N'E0059', N'2025-02-28', 7, 794, N'Debit Card'),
        (N'E0060', N'2025-03-02', 2, 842, N'Debit Card'),
        (N'E0061', N'2025-03-03', 1, 10000, N'UPI'),
        (N'E0062', N'2025-03-04', 3, 145, N'Cash'),
        (N'E0063', N'2025-03-04', 7, 730, N'UPI'),
        (N'E0064', N'2025-03-05', 4, 680, N'Credit Card'),
        (N'E0065', N'2025-03-06', 7, 670, N'Credit Card'),
        (N'E0066', N'2025-03-07', 8, 289, N'Debit Card'),
        (N'E0067', N'2025-03-08', 2, 664, N'UPI'),
        (N'E0068', N'2025-03-08', 3, 149, N'UPI'),
        (N'E0069', N'2025-03-08', 6, 353, N'Cash'),
        (N'E0070', N'2025-03-09', 3, 156, N'UPI'),
        (N'E0071', N'2025-03-11', 3, 200, N'UPI'),
        (N'E0072', N'2025-03-12', 4, 460, N'Credit Card'),
        (N'E0073', N'2025-03-12', 8, 383, N'Credit Card'),
        (N'E0074', N'2025-03-14', 2, 918, N'Cash'),
        (N'E0075', N'2025-03-15', 3, 142, N'Cash'),
        (N'E0076', N'2025-03-16', 6, 413, N'UPI'),
        (N'E0077', N'2025-03-17', 3, 165, N'Cash'),
        (N'E0078', N'2025-03-17', 5, 1400, N'Debit Card'),
        (N'E0079', N'2025-03-19', 3, 169, N'UPI'),
        (N'E0080', N'2025-03-20', 2, 708, N'Debit Card'),
        (N'E0081', N'2025-03-20', 4, 760, N'UPI'),
        (N'E0082', N'2025-03-21', 8, 328, N'Credit Card'),
        (N'E0083', N'2025-03-23', 3, 188, N'UPI'),
        (N'E0084', N'2025-03-23', 6, 281, N'Credit Card'),
        (N'E0085', N'2025-03-25', 6, 294, N'Credit Card'),
        (N'E0086', N'2025-03-26', 2, 968, N'UPI'),
        (N'E0087', N'2025-03-27', 6, 259, N'UPI'),
        (N'E0088', N'2025-03-29', 3, 232, N'Cash'),
        (N'E0089', N'2025-03-31', 3, 154, N'UPI'),
        (N'E0090', N'2025-04-02', 2, 999, N'UPI'),
        (N'E0091', N'2025-04-02', 3, 133, N'Cash'),
        (N'E0092', N'2025-04-03', 1, 10000, N'UPI'),
        (N'E0093', N'2025-04-03', 8, 340, N'Debit Card'),
        (N'E0094', N'2025-04-05', 3, 172, N'UPI'),
        (N'E0095', N'2025-04-05', 4, 790, N'Debit Card'),
        (N'E0096', N'2025-04-07', 3, 183, N'Cash'),
        (N'E0097', N'2025-04-07', 6, 337, N'UPI'),
        (N'E0098', N'2025-04-08', 2, 881, N'Credit Card'),
        (N'E0099', N'2025-04-08', 3, 177, N'UPI'),
        (N'E0100', N'2025-04-09', 3, 179, N'UPI'),
        (N'E0101', N'2025-04-09', 6, 221, N'Credit Card'),
        (N'E0102', N'2025-04-12', 4, 627, N'Credit Card'),
        (N'E0103', N'2025-04-13', 6, 284, N'Credit Card'),
        (N'E0104', N'2025-04-14', 2, 595, N'Credit Card'),
        (N'E0105', N'2025-04-15', 3, 135, N'UPI'),
        (N'E0106', N'2025-04-16', 6, 387, N'UPI'),
        (N'E0107', N'2025-04-17', 3, 172, N'UPI'),
        (N'E0108', N'2025-04-17', 5, 600, N'Cash'),
        (N'E0109', N'2025-04-20', 2, 741, N'UPI'),
        (N'E0110', N'2025-04-20', 3, 157, N'UPI'),
        (N'E0111', N'2025-04-20', 4, 783, N'Credit Card'),
        (N'E0112', N'2025-04-24', 3, 147, N'Cash'),
        (N'E0113', N'2025-04-26', 2, 984, N'UPI'),
        (N'E0114', N'2025-04-26', 6, 271, N'UPI'),
        (N'E0115', N'2025-04-26', 7, 1091, N'Debit Card'),
        (N'E0116', N'2025-04-28', 3, 145, N'UPI'),
        (N'E0117', N'2025-04-29', 8, 243, N'Credit Card'),
        (N'E0118', N'2025-04-30', 7, 609, N'UPI'),
        (N'E0119', N'2025-04-30', 8, 317, N'Debit Card'),
        (N'E0120', N'2025-05-02', 2, 1032, N'UPI'),
        (N'E0121', N'2025-05-02', 6, 385, N'UPI'),
        (N'E0122', N'2025-05-03', 1, 10000, N'UPI'),
        (N'E0123', N'2025-05-03', 8, 282, N'UPI'),
        (N'E0124', N'2025-05-04', 6, 355, N'Credit Card'),
        (N'E0125', N'2025-05-05', 4, 973, N'Credit Card'),
        (N'E0126', N'2025-05-06', 8, 499, N'Debit Card'),
        (N'E0127', N'2025-05-07', 3, 150, N'UPI'),
        (N'E0128', N'2025-05-07', 7, 741, N'Credit Card'),
        (N'E0129', N'2025-05-08', 2, 1074, N'UPI'),
        (N'E0130', N'2025-05-10', 3, 139, N'Cash'),
        (N'E0131', N'2025-05-11', 6, 276, N'Credit Card'),
        (N'E0132', N'2025-05-12', 4, 752, N'UPI'),
        (N'E0133', N'2025-05-14', 2, 566, N'Debit Card'),
        (N'E0134', N'2025-05-15', 3, 238, N'UPI'),
        (N'E0135', N'2025-05-15', 6, 259, N'UPI'),
        (N'E0136', N'2025-05-16', 6, 425, N'Debit Card'),
        (N'E0137', N'2025-05-17', 3, 205, N'UPI'),
        (N'E0138', N'2025-05-17', 5, 1100, N'Debit Card'),
        (N'E0139', N'2025-05-20', 2, 1011, N'Credit Card'),
        (N'E0140', N'2025-05-20', 3, 139, N'Cash'),
        (N'E0141', N'2025-05-20', 4, 575, N'UPI'),
        (N'E0142', N'2025-05-22', 7, 759, N'Credit Card'),
        (N'E0143', N'2025-05-23', 3, 150, N'Cash'),
        (N'E0144', N'2025-05-23', 8, 319, N'Credit Card'),
        (N'E0145', N'2025-05-24', 3, 181, N'Cash'),
        (N'E0146', N'2025-05-25', 3, 211, N'UPI'),
        (N'E0147', N'2025-05-26', 2, 617, N'Credit Card'),
        (N'E0148', N'2025-05-27', 3, 219, N'Cash'),
        (N'E0149', N'2025-05-28', 3, 168, N'Cash'),
        (N'E0150', N'2025-06-01', 6, 308, N'UPI'),
        (N'E0151', N'2025-06-02', 2, 967, N'UPI'),
        (N'E0152', N'2025-06-02', 8, 396, N'UPI'),
        (N'E0153', N'2025-06-03', 1, 10000, N'UPI'),
        (N'E0154', N'2025-06-04', 3, 129, N'UPI'),
        (N'E0155', N'2025-06-04', 7, 589, N'UPI'),
        (N'E0156', N'2025-06-05', 3, 137, N'Cash'),
        (N'E0157', N'2025-06-05', 4, 627, N'Credit Card'),
        (N'E0158', N'2025-06-06', 6, 377, N'Debit Card'),
        (N'E0159', N'2025-06-08', 2, 1054, N'Credit Card'),
        (N'E0160', N'2025-06-09', 3, 136, N'UPI'),
        (N'E0161', N'2025-06-11', 6, 353, N'Debit Card'),
        (N'E0162', N'2025-06-12', 3, 150, N'UPI'),
        (N'E0163', N'2025-06-12', 4, 954, N'Debit Card'),
        (N'E0164', N'2025-06-13', 3, 211, N'Cash'),
        (N'E0165', N'2025-06-14', 2, 589, N'Cash'),
        (N'E0166', N'2025-06-16', 3, 187, N'UPI'),
        (N'E0167', N'2025-06-16', 7, 711, N'Debit Card'),
        (N'E0168', N'2025-06-17', 5, 1900, N'Credit Card'),
        (N'E0169', N'2025-06-20', 2, 752, N'UPI'),
        (N'E0170', N'2025-06-20', 4, 619, N'Debit Card'),
        (N'E0171', N'2025-06-20', 8, 309, N'UPI'),
        (N'E0172', N'2025-06-21', 3, 219, N'Cash'),
        (N'E0173', N'2025-06-21', 6, 298, N'Credit Card'),
        (N'E0174', N'2025-06-21', 8, 295, N'UPI'),
        (N'E0175', N'2025-06-23', 3, 131, N'UPI'),
        (N'E0176', N'2025-06-24', 3, 149, N'UPI'),
        (N'E0177', N'2025-06-25', 6, 364, N'Credit Card'),
        (N'E0178', N'2025-06-26', 2, 1038, N'UPI'),
        (N'E0179', N'2025-06-30', 3, 151, N'UPI'),
        (N'E0180', N'2025-07-01', 6, 362, N'Cash'),
        (N'E0181', N'2025-07-02', 2, 1144, N'Debit Card'),
        (N'E0182', N'2025-07-02', 8, 568, N'Credit Card'),
        (N'E0183', N'2025-07-03', 1, 10000, N'UPI'),
        (N'E0184', N'2025-07-03', 7, 578, N'Credit Card'),
        (N'E0185', N'2025-07-05', 4, 588, N'Credit Card'),
        (N'E0186', N'2025-07-07', 8, 607, N'Credit Card'),
        (N'E0187', N'2025-07-08', 2, 675, N'Credit Card'),
        (N'E0188', N'2025-07-08', 3, 215, N'Cash'),
        (N'E0189', N'2025-07-12', 3, 182, N'Cash'),
        (N'E0190', N'2025-07-12', 4, 855, N'Debit Card'),
        (N'E0191', N'2025-07-14', 2, 975, N'UPI'),
        (N'E0192', N'2025-07-15', 3, 237, N'Cash'),
        (N'E0193', N'2025-07-15', 6, 278, N'Credit Card'),
        (N'E0194', N'2025-07-16', 3, 178, N'UPI'),
        (N'E0195', N'2025-07-17', 3, 248, N'Cash'),
        (N'E0196', N'2025-07-18', 3, 171, N'UPI'),
        (N'E0197', N'2025-07-18', 6, 312, N'UPI'),
        (N'E0198', N'2025-07-20', 2, 721, N'UPI'),
        (N'E0199', N'2025-07-20', 4, 557, N'Debit Card'),
        (N'E0200', N'2025-07-21', 6, 355, N'Credit Card'),
        (N'E0201', N'2025-07-21', 7, 822, N'UPI'),
        (N'E0202', N'2025-07-22', 3, 162, N'UPI'),
        (N'E0203', N'2025-07-22', 8, 564, N'Debit Card'),
        (N'E0204', N'2025-07-23', 8, 488, N'Debit Card'),
        (N'E0205', N'2025-07-24', 3, 204, N'UPI'),
        (N'E0206', N'2025-07-24', 8, 673, N'Debit Card'),
        (N'E0207', N'2025-07-25', 6, 293, N'Credit Card'),
        (N'E0208', N'2025-07-26', 2, 685, N'Cash'),
        (N'E0209', N'2025-07-28', 3, 177, N'UPI'),
        (N'E0210', N'2025-07-31', 3, 126, N'UPI'),
        (N'E0211', N'2025-08-02', 2, 1298, N'Debit Card'),
        (N'E0212', N'2025-08-03', 1, 10000, N'UPI'),
        (N'E0213', N'2025-08-03', 6, 338, N'Cash'),
        (N'E0214', N'2025-08-03', 7, 877, N'UPI'),
        (N'E0215', N'2025-08-05', 3, 121, N'Cash'),
        (N'E0216', N'2025-08-05', 4, 583, N'Debit Card'),
        (N'E0217', N'2025-08-05', 8, 298, N'UPI'),
        (N'E0218', N'2025-08-06', 3, 160, N'Cash'),
        (N'E0219', N'2025-08-07', 8, 368, N'Cash'),
        (N'E0220', N'2025-08-08', 2, 739, N'Credit Card'),
        (N'E0221', N'2025-08-08', 3, 202, N'Cash'),
        (N'E0222', N'2025-08-09', 3, 191, N'Cash'),
        (N'E0223', N'2025-08-10', 6, 381, N'Credit Card'),
        (N'E0224', N'2025-08-11', 3, 210, N'UPI'),
        (N'E0225', N'2025-08-12', 4, 640, N'UPI'),
        (N'E0226', N'2025-08-13', 3, 151, N'UPI'),
        (N'E0227', N'2025-08-14', 2, 873, N'Debit Card'),
        (N'E0228', N'2025-08-16', 7, 923, N'Credit Card'),
        (N'E0229', N'2025-08-17', 5, 800, N'UPI'),
        (N'E0230', N'2025-08-17', 8, 434, N'UPI'),
        (N'E0231', N'2025-08-19', 3, 106, N'UPI'),
        (N'E0232', N'2025-08-20', 2, 845, N'UPI'),
        (N'E0233', N'2025-08-20', 4, 777, N'Credit Card'),
        (N'E0234', N'2025-08-21', 3, 209, N'Cash'),
        (N'E0235', N'2025-08-21', 6, 284, N'Credit Card'),
        (N'E0236', N'2025-08-22', 3, 210, N'Cash'),
        (N'E0237', N'2025-08-26', 2, 745, N'Debit Card'),
        (N'E0238', N'2025-08-29', 6, 408, N'UPI'),
        (N'E0239', N'2025-08-31', 3, 140, N'UPI'),
        (N'E0240', N'2025-08-31', 6, 389, N'UPI'),
        (N'E0241', N'2025-09-01', 6, 243, N'Credit Card'),
        (N'E0242', N'2025-09-02', 2, 1018, N'UPI'),
        (N'E0243', N'2025-09-03', 1, 10000, N'UPI'),
        (N'E0244', N'2025-09-03', 3, 167, N'UPI'),
        (N'E0245', N'2025-09-03', 8, 335, N'UPI'),
        (N'E0246', N'2025-09-05', 4, 575, N'UPI'),
        (N'E0247', N'2025-09-06', 6, 339, N'Credit Card'),
        (N'E0248', N'2025-09-06', 8, 394, N'UPI'),
        (N'E0249', N'2025-09-07', 3, 158, N'Cash'),
        (N'E0250', N'2025-09-08', 2, 858, N'UPI'),
        (N'E0251', N'2025-09-11', 6, 394, N'UPI'),
        (N'E0252', N'2025-09-12', 4, 590, N'UPI'),
        (N'E0253', N'2025-09-13', 3, 226, N'UPI'),
        (N'E0254', N'2025-09-13', 6, 348, N'Credit Card'),
        (N'E0255', N'2025-09-14', 2, 695, N'UPI'),
        (N'E0256', N'2025-09-14', 3, 128, N'Cash'),
        (N'E0257', N'2025-09-17', 5, 1200, N'UPI'),
        (N'E0258', N'2025-09-18', 6, 376, N'Credit Card'),
        (N'E0259', N'2025-09-18', 7, 880, N'Credit Card'),
        (N'E0260', N'2025-09-19', 3, 195, N'UPI'),
        (N'E0261', N'2025-09-20', 2, 1020, N'UPI'),
        (N'E0262', N'2025-09-20', 4, 735, N'UPI'),
        (N'E0263', N'2025-09-23', 3, 206, N'UPI'),
        (N'E0264', N'2025-09-24', 3, 131, N'UPI'),
        (N'E0265', N'2025-09-25', 3, 191, N'Cash'),
        (N'E0266', N'2025-09-26', 2, 709, N'UPI'),
        (N'E0267', N'2025-09-26', 3, 160, N'Cash'),
        (N'E0268', N'2025-09-27', 7, 720, N'Credit Card'),
        (N'E0269', N'2025-09-28', 3, 138, N'UPI'),
        (N'E0270', N'2025-09-29', 8, 271, N'UPI'),
        (N'E0271', N'2025-10-02', 2, 1056, N'UPI'),
        (N'E0272', N'2025-10-02', 3, 187, N'Cash'),
        (N'E0273', N'2025-10-03', 1, 10000, N'UPI'),
        (N'E0274', N'2025-10-03', 6, 419, N'UPI'),
        (N'E0275', N'2025-10-05', 3, 201, N'UPI'),
        (N'E0276', N'2025-10-05', 4, 613, N'UPI'),
        (N'E0277', N'2025-10-05', 7, 1586, N'Credit Card'),
        (N'E0278', N'2025-10-06', 6, 515, N'Credit Card'),
        (N'E0279', N'2025-10-06', 8, 781, N'Credit Card'),
        (N'E0280', N'2025-10-08', 2, 644, N'UPI'),
        (N'E0281', N'2025-10-09', 3, 194, N'UPI'),
        (N'E0282', N'2025-10-12', 4, 642, N'UPI'),
        (N'E0283', N'2025-10-13', 6, 355, N'Credit Card'),
        (N'E0284', N'2025-10-14', 2, 861, N'Credit Card'),
        (N'E0285', N'2025-10-15', 3, 167, N'Cash'),
        (N'E0286', N'2025-10-15', 6, 317, N'UPI'),
        (N'E0287', N'2025-10-17', 3, 221, N'Cash'),
        (N'E0288', N'2025-10-17', 5, 600, N'UPI'),
        (N'E0289', N'2025-10-18', 6, 294, N'Cash'),
        (N'E0290', N'2025-10-18', 7, 1418, N'Credit Card'),
        (N'E0291', N'2025-10-20', 2, 986, N'UPI'),
        (N'E0292', N'2025-10-20', 3, 192, N'UPI'),
        (N'E0293', N'2025-10-20', 4, 645, N'Debit Card'),
        (N'E0294', N'2025-10-21', 7, 1170, N'Credit Card'),
        (N'E0295', N'2025-10-22', 3, 204, N'UPI'),
        (N'E0296', N'2025-10-22', 8, 481, N'Credit Card'),
        (N'E0297', N'2025-10-23', 3, 116, N'UPI'),
        (N'E0298', N'2025-10-25', 3, 138, N'UPI'),
        (N'E0299', N'2025-10-26', 2, 853, N'UPI'),
        (N'E0300', N'2025-10-26', 7, 1326, N'Credit Card'),
        (N'E0301', N'2025-10-26', 8, 538, N'Credit Card'),
        (N'E0302', N'2025-10-28', 3, 180, N'Cash'),
        (N'E0303', N'2025-11-02', 2, 801, N'UPI'),
        (N'E0304', N'2025-11-02', 3, 211, N'UPI'),
        (N'E0305', N'2025-11-03', 1, 10000, N'UPI'),
        (N'E0306', N'2025-11-04', 3, 192, N'UPI'),
        (N'E0307', N'2025-11-05', 4, 506, N'UPI'),
        (N'E0308', N'2025-11-07', 3, 154, N'UPI'),
        (N'E0309', N'2025-11-08', 2, 898, N'Debit Card'),
        (N'E0310', N'2025-11-08', 3, 162, N'Cash'),
        (N'E0311', N'2025-11-09', 8, 270, N'UPI'),
        (N'E0312', N'2025-11-12', 3, 189, N'UPI'),
        (N'E0313', N'2025-11-12', 4, 674, N'Credit Card'),
        (N'E0314', N'2025-11-12', 6, 340, N'UPI'),
        (N'E0315', N'2025-11-14', 2, 620, N'UPI'),
        (N'E0316', N'2025-11-14', 3, 187, N'Cash'),
        (N'E0317', N'2025-11-16', 6, 267, N'Credit Card'),
        (N'E0318', N'2025-11-18', 7, 855, N'Credit Card'),
        (N'E0319', N'2025-11-18', 8, 387, N'Credit Card'),
        (N'E0320', N'2025-11-19', 6, 448, N'Credit Card'),
        (N'E0321', N'2025-11-20', 2, 620, N'UPI'),
        (N'E0322', N'2025-11-20', 4, 720, N'Credit Card'),
        (N'E0323', N'2025-11-23', 3, 159, N'UPI'),
        (N'E0324', N'2025-11-24', 3, 115, N'Cash'),
        (N'E0325', N'2025-11-24', 6, 384, N'Cash'),
        (N'E0326', N'2025-11-24', 7, 845, N'Credit Card'),
        (N'E0327', N'2025-11-26', 2, 1061, N'Debit Card'),
        (N'E0328', N'2025-11-28', 3, 151, N'UPI'),
        (N'E0329', N'2025-11-29', 8, 343, N'Credit Card'),
        (N'E0330', N'2025-11-30', 3, 180, N'Cash'),
        (N'E0331', N'2025-11-30', 6, 361, N'Credit Card'),
        (N'E0332', N'2025-12-02', 2, 1047, N'Debit Card'),
        (N'E0333', N'2025-12-02', 3, 229, N'UPI'),
        (N'E0334', N'2025-12-03', 1, 10000, N'UPI'),
        (N'E0335', N'2025-12-03', 7, 1628, N'Credit Card'),
        (N'E0336', N'2025-12-05', 4, 847, N'UPI'),
        (N'E0337', N'2025-12-06', 6, 576, N'Credit Card'),
        (N'E0338', N'2025-12-07', 8, 652, N'Cash'),
        (N'E0339', N'2025-12-08', 2, 768, N'Debit Card'),
        (N'E0340', N'2025-12-08', 3, 234, N'UPI'),
        (N'E0341', N'2025-12-11', 3, 129, N'UPI'),
        (N'E0342', N'2025-12-12', 4, 627, N'UPI'),
        (N'E0343', N'2025-12-12', 6, 443, N'Credit Card'),
        (N'E0344', N'2025-12-14', 2, 644, N'UPI'),
        (N'E0345', N'2025-12-16', 8, 716, N'Credit Card'),
        (N'E0346', N'2025-12-17', 5, 1200, N'Cash'),
        (N'E0347', N'2025-12-17', 6, 516, N'Credit Card'),
        (N'E0348', N'2025-12-18', 3, 183, N'UPI'),
        (N'E0349', N'2025-12-19', 3, 215, N'UPI'),
        (N'E0350', N'2025-12-20', 2, 655, N'UPI'),
        (N'E0351', N'2025-12-20', 3, 145, N'UPI'),
        (N'E0352', N'2025-12-20', 4, 626, N'Credit Card'),
        (N'E0353', N'2025-12-20', 6, 305, N'Cash'),
        (N'E0354', N'2025-12-20', 8, 981, N'Cash'),
        (N'E0355', N'2025-12-21', 3, 186, N'UPI'),
        (N'E0356', N'2025-12-23', 7, 1527, N'Credit Card'),
        (N'E0357', N'2025-12-24', 6, 360, N'Debit Card'),
        (N'E0358', N'2025-12-26', 2, 1086, N'Cash'),
        (N'E0359', N'2025-12-26', 3, 121, N'UPI'),
        (N'E0360', N'2025-12-27', 3, 122, N'Cash'),
        (N'E0361', N'2025-12-29', 7, 1845, N'Debit Card'),
        (N'E0362', N'2025-12-29', 8, 1151, N'Cash'),
        (N'E0363', N'2025-12-30', 3, 236, N'UPI');

    INSERT INTO @SeedIncome (MonthStart, IncomeINR)
    VALUES
        (N'2025-01-01', 33000),
        (N'2025-02-01', 33000),
        (N'2025-03-01', 33000),
        (N'2025-04-01', 33000),
        (N'2025-05-01', 33000),
        (N'2025-06-01', 33000),
        (N'2025-07-01', 33000),
        (N'2025-08-01', 33000),
        (N'2025-09-01', 33000),
        (N'2025-10-01', 33000),
        (N'2025-11-01', 33000),
        (N'2025-12-01', 37000);

    INSERT INTO @SeedSavings (MonthStart, SavingCategory, AmountINR)
    VALUES
        (N'2025-01-01', N'Emergency Fund', 4600),
        (N'2025-01-01', N'Mutual Funds', 4025),
        (N'2025-01-01', N'Fixed Deposit', 2875),
        (N'2025-02-01', N'Emergency Fund', 4720),
        (N'2025-02-01', N'Mutual Funds', 4130),
        (N'2025-02-01', N'Fixed Deposit', 2950),
        (N'2025-03-01', N'Emergency Fund', 3960),
        (N'2025-03-01', N'Mutual Funds', 3465),
        (N'2025-03-01', N'Fixed Deposit', 2475),
        (N'2025-04-01', N'Emergency Fund', 4120),
        (N'2025-04-01', N'Mutual Funds', 3605),
        (N'2025-04-01', N'Fixed Deposit', 2575),
        (N'2025-05-01', N'Emergency Fund', 3680),
        (N'2025-05-01', N'Mutual Funds', 3220),
        (N'2025-05-01', N'Fixed Deposit', 2300),
        (N'2025-06-01', N'Emergency Fund', 3560),
        (N'2025-06-01', N'Mutual Funds', 3115),
        (N'2025-06-01', N'Fixed Deposit', 2225),
        (N'2025-07-01', N'Emergency Fund', 3600),
        (N'2025-07-01', N'Mutual Funds', 3150),
        (N'2025-07-01', N'Fixed Deposit', 2250),
        (N'2025-08-01', N'Emergency Fund', 3720),
        (N'2025-08-01', N'Mutual Funds', 3255),
        (N'2025-08-01', N'Fixed Deposit', 2325),
        (N'2025-09-01', N'Emergency Fund', 3840),
        (N'2025-09-01', N'Mutual Funds', 3360),
        (N'2025-09-01', N'Fixed Deposit', 2400),
        (N'2025-10-01', N'Emergency Fund', 2040),
        (N'2025-10-01', N'Mutual Funds', 1785),
        (N'2025-10-01', N'Fixed Deposit', 1275),
        (N'2025-11-01', N'Emergency Fund', 4360),
        (N'2025-11-01', N'Mutual Funds', 3815),
        (N'2025-11-01', N'Fixed Deposit', 2725),
        (N'2025-12-01', N'Emergency Fund', 2800),
        (N'2025-12-01', N'Mutual Funds', 2450),
        (N'2025-12-01', N'Fixed Deposit', 1750);

    IF EXISTS (
        SELECT 1 FROM dbo.Categories t JOIN @SeedCategories s ON t.CategoryID=s.CategoryID
        WHERE t.Category<>s.Category
    ) THROW 50001,'Existing category keys differ from this sample. Seed changes were rolled back.',1;
    IF EXISTS (
        SELECT 1 FROM dbo.Expenses t JOIN @SeedExpenses s ON t.ExpenseID=s.ExpenseID
        WHERE t.ExpenseDate<>s.ExpenseDate OR t.CategoryID<>s.CategoryID OR t.AmountINR<>s.AmountINR
           OR (t.PaymentMethod IS NOT NULL AND t.PaymentMethod<>s.PaymentMethod)
    ) THROW 50002,'Existing expense keys differ from this sample. Seed changes were rolled back.',1;
    IF EXISTS (
        SELECT 1 FROM dbo.Income t JOIN @SeedIncome s ON t.MonthStart=s.MonthStart
        WHERE t.IncomeINR<>s.IncomeINR
    ) THROW 50003,'Existing income keys differ from this sample. Seed changes were rolled back.',1;
    IF EXISTS (
        SELECT 1 FROM dbo.Savings t JOIN @SeedSavings s ON t.MonthStart=s.MonthStart AND t.SavingCategory=s.SavingCategory
        WHERE t.AmountINR<>s.AmountINR
    ) THROW 50004,'Existing savings keys differ from this sample. Seed changes were rolled back.',1;

    INSERT dbo.Categories (CategoryID,Category)
    SELECT s.CategoryID,s.Category FROM @SeedCategories s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Categories t WHERE t.CategoryID=s.CategoryID);

    -- Upgrade only missing payment methods on exact matching sample rows.
    UPDATE t SET PaymentMethod=s.PaymentMethod
    FROM dbo.Expenses t JOIN @SeedExpenses s ON t.ExpenseID=s.ExpenseID
    WHERE t.PaymentMethod IS NULL;

    INSERT dbo.Expenses (ExpenseID,ExpenseDate,CategoryID,AmountINR,PaymentMethod)
    SELECT s.ExpenseID,s.ExpenseDate,s.CategoryID,s.AmountINR,s.PaymentMethod FROM @SeedExpenses s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Expenses t WHERE t.ExpenseID=s.ExpenseID);
    INSERT dbo.Income (MonthStart,IncomeINR)
    SELECT s.MonthStart,s.IncomeINR FROM @SeedIncome s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Income t WHERE t.MonthStart=s.MonthStart);
    INSERT dbo.Savings (MonthStart,SavingCategory,AmountINR)
    SELECT s.MonthStart,s.SavingCategory,s.AmountINR FROM @SeedSavings s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Savings t WHERE t.MonthStart=s.MonthStart AND t.SavingCategory=s.SavingCategory);

    IF EXISTS (SELECT 1 FROM dbo.Expenses WHERE PaymentMethod IS NULL)
        THROW 50005,'Set PaymentMethod on existing non-sample expense rows before rerunning. Seed changes were rolled back.',1;
    IF EXISTS (SELECT 1 FROM dbo.Expenses WHERE PaymentMethod NOT IN ('UPI','Credit Card','Debit Card','Cash'))
        THROW 50006,'PaymentMethod must be UPI, Credit Card, Debit Card or Cash. Seed changes were rolled back.',1;
    IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(N'dbo.Expenses') AND name=N'PaymentMethod' AND is_nullable=1)
        ALTER TABLE dbo.Expenses ALTER COLUMN PaymentMethod varchar(12) NOT NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE parent_object_id=OBJECT_ID(N'dbo.Expenses') AND name=N'CK_Expenses_PaymentMethod')
        ALTER TABLE dbo.Expenses WITH CHECK ADD CONSTRAINT CK_Expenses_PaymentMethod
            CHECK (PaymentMethod IN ('UPI','Credit Card','Debit Card','Cash'));
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT 'Expenses' AS SourceTable,COUNT_BIG(*) AS [RowCount],SUM(AmountINR) AS AmountINR FROM dbo.Expenses
UNION ALL SELECT 'Income',COUNT_BIG(*),SUM(IncomeINR) FROM dbo.Income
UNION ALL SELECT 'Savings',COUNT_BIG(*),SUM(AmountINR) FROM dbo.Savings;
GO
