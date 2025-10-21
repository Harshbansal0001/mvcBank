CREATE DATABASE BankDb;



USE BankDB;



--User login table(having all the users(E,M,C) and hash password

--CREATE TABLE UserLogin (
--    UserId INT IDENTITY(1,1) primary key,
--    UserPassword VARBINARY(256) NOT NULL,      
--    RoleType VARCHAR(20) NOT NULL CHECK (RoleType IN ('EMPLOYEE','CUSTOMER','MANAGER')),
--    CreatedAt DATETIME DEFAULT GETDATE()
--);

--Department table

CREATE TABLE Department (
    DeptNum INT IDENTITY(1,1),
    DeptID AS CONCAT('DEPT', RIGHT('00' + CAST(DeptNum AS VARCHAR(2)), 2)) PERSISTED PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL UNIQUE
);

--Employees Table

CREATE TABLE Employee (
    EmpNum INT IDENTITY(10000,1),
    EmpID AS RIGHT('00000' + CAST(EmpNum AS VARCHAR(5)), 5) PERSISTED PRIMARY KEY,
    EmpName NVARCHAR(100) NOT NULL,
    DeptID VARCHAR(6) NULL,
    EmpType CHAR(1) NOT NULL CHECK (EmpType IN ('E','M')),
    PAN CHAR(8) NOT NULL UNIQUE CHECK (PAN LIKE '[A-Z][A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9]'),
    EmpPassword VARBINARY(256) NOT NULL,
    CONSTRAINT FK_Employee_Department FOREIGN KEY (DeptID) REFERENCES Department(DeptID),
    CONSTRAINT CK_DeptRequiredForEmployee CHECK (
        (EmpType = 'E' AND DeptID IS NOT NULL)
        OR (EmpType = 'M' AND DeptID IS NULL))
);

--Customer Table

CREATE TABLE Customer (
    CustNum INT IDENTITY(10000,1),
    CustID AS CONCAT('MLA', RIGHT('00000' + CAST(CustNum AS VARCHAR(5)), 5)) PERSISTED PRIMARY KEY,
    CustName NVARCHAR(100) NOT NULL,
    DOB DATE NOT NULL,
    PAN CHAR(8) UNIQUE NOT NULL CHECK (PAN LIKE '[A-Z][A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9]'),
    PhoneNumber VARCHAR(15) NOT NULL,
	Gender bit NOT NULL,
    Address NVARCHAR(255) NOT NULL,
    CustPassword VARBINARY(256) NOT NULL,
);

--Accounts table

CREATE TABLE Account (
    AccNum INT IDENTITY(1,1),
    AccountID AS 
        CASE 
            WHEN AccountType = 'SAVINGS' THEN CONCAT('SB', RIGHT('00000' + CAST(AccNum AS VARCHAR(5)), 5))
            WHEN AccountType = 'FIXED-DEPOSIT' THEN CONCAT('FD', RIGHT('00000' + CAST(AccNum AS VARCHAR(5)), 5))
            WHEN AccountType = 'LOAN' THEN CONCAT('LN', RIGHT('00000' + CAST(AccNum AS VARCHAR(5)), 5))
        END PERSISTED PRIMARY KEY,
    AccountType VARCHAR(15) NOT NULL CHECK (AccountType IN ('SAVINGS','FIXED-DEPOSIT','LOAN'))

);

--SavingAccounts Table

CREATE TABLE SavingsAccount (
    SBNum INT IDENTITY(1,1),
    SBAccountID AS CONCAT('SB', RIGHT('00000' + CAST(SBNum AS VARCHAR(5)), 5)) PERSISTED PRIMARY KEY,
    CustomerID VARCHAR(8) UNIQUE NOT NULL,
    Balance DECIMAL(12,2) NOT NULL CHECK (Balance >= 1000),
	Status varchar(20) default 'Pending',
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustID)
);

--FD Account Table

CREATE TABLE FixedDepositAccount (
    FDNum INT IDENTITY(1,1),
    FDAccountID AS CONCAT('FD', RIGHT('00000' + CAST(FDNum AS VARCHAR(5)), 5)) PERSISTED PRIMARY KEY,
    CustomerID VARCHAR(8) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    DepositAmount DECIMAL(12,2) NOT NULL CHECK (DepositAmount >= 10000),
	Status varchar(20) default 'Pending',
    FDROI DECIMAL(4,2) NOT NULL,
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustID)
);

--LoanAccount Table

CREATE TABLE LoanAccount (
    LNNum INT IDENTITY(1,1),
    LNAccountID AS CONCAT('LN', RIGHT('00000' + CAST(LNNum AS VARCHAR(5)), 5)) PERSISTED PRIMARY KEY,
    CustomerID VARCHAR(8) NOT NULL,
    LoanAmount DECIMAL(12,2) NOT NULL CHECK (LoanAmount >= 10000),
    StartDate DATE NOT NULL,
    TenureMonths INT NOT NULL CHECK (TenureMonths > 0),
    LNROI DECIMAL(4,2) NOT NULL CHECK (LNROI BETWEEN 0 AND 20),
	Status varchar(20) default 'Pending',
    EMIAmount DECIMAL(12,2) NOT NULL CHECK (EMIAmount > 0),
    FOREIGN KEY (CustomerID) REFERENCES Customer(CustID)
);

--SavingsTrasnaction Table

CREATE TABLE SavingsTransaction (
    TransactionNum INT IDENTITY(1,1),
    TransactionID AS CONCAT('ST', RIGHT('00000' + CAST(TransactionNum AS VARCHAR(5)), 5)) PERSISTED PRIMARY KEY,
    SBAccountID VARCHAR(7) NOT NULL,
    TransactionDate DATETIME DEFAULT GETDATE(),
    TransactionType CHAR(1) NOT NULL CHECK (TransactionType IN ('D','W')),
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount >= 100),
    FOREIGN KEY (SBAccountID) REFERENCES SavingsAccount(SBAccountID)

);

--Loan Trasnaction table

CREATE TABLE LoanTransaction (
    LoanTransNum INT IDENTITY(1,1),
    LoanTransactionID AS CONCAT('LT', RIGHT('00000' + CAST(LoanTransNum AS VARCHAR(5)), 5)) PERSISTED PRIMARY KEY,
    LNAccountID VARCHAR(7) NOT NULL,
    EMIDate_Actual DATE NOT NULL,   -- Expected EMI Date
    EMIDate_Paid DATE NULL,         -- Date actually paid
    LatePenalty DECIMAL(10,2) NULL CHECK (LatePenalty >= 0),
    Amount DECIMAL(12,2) NOT NULL CHECK (Amount > 0),
    Outstanding DECIMAL(12,2) NOT NULL CHECK (Outstanding >= 0),
    FOREIGN KEY (LNAccountID) REFERENCES LoanAccount(LNAccountID),
    CONSTRAINT CK_Loan_EMIDates CHECK (EMIDate_Paid IS NULL OR EMIDate_Paid >= EMIDate_Actual)

);

--Fd Transactioon table

CREATE TABLE FDTransaction (
    FDTransNum INT IDENTITY(1,1),
    FDTransactionID AS CONCAT('FT', RIGHT('00000' + CAST(FDTransNum AS VARCHAR(5)), 5)) PERSISTED PRIMARY KEY,
    FDAccountID VARCHAR(7) NOT NULL,
    TransactionDate DATETIME DEFAULT GETDATE(),
    FDType CHAR(1) NOT NULL CHECK (FDType IN ('O','C')),  -- O=Open, C=Close
    Amount DECIMAL(12,2) NULL,
    FOREIGN KEY (FDAccountID) REFERENCES FixedDepositAccount(FDAccountID)

);

select * from Customer

INSERT INTO Department (DeptName) VALUES ('Loan');
INSERT INTO Department (DeptName) VALUES ('Savings');






INSERT INTO Employee (EmpName, DeptID, EmpType, PAN, EmpPassword)
VALUES
-- Employees assigned to Loan and Savings departments
('Meena Joshi', 'DEPT01', 'E', 'ABCD1234', CONVERT(VARBINARY(256), 'loanpass')),
('Amit Desai', 'DEPT02', 'E', 'EFGH5678', CONVERT(VARBINARY(256), 'savingpass')),

-- Managers (no department assigned)
('Ravi Kumar', NULL, 'M', 'IJKL9012', CONVERT(VARBINARY(256), 'managerpass')),
('Priya Menon', NULL, 'M', 'MNOP3456', CONVERT(VARBINARY(256), 'adminpass'));

select * from Employee
select * from LoanAccount