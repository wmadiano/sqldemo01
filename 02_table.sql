USE DemoRetailDb;
GO

-- Clean up objects to allow reruns during the demo
IF OBJECT_ID('dbo.OrderItem', 'U') IS NOT NULL DROP TABLE dbo.OrderItem;
IF OBJECT_ID('dbo.SalesOrder', 'U') IS NOT NULL DROP TABLE dbo.SalesOrder;
IF OBJECT_ID('dbo.Product', 'U') IS NOT NULL DROP TABLE dbo.Product;
IF OBJECT_ID('dbo.Customer', 'U') IS NOT NULL DROP TABLE dbo.Customer;
IF OBJECT_ID('dbo.JobExecutionLog', 'U') IS NOT NULL DROP TABLE dbo.JobExecutionLog;
GO

-- Stores people placing orders
CREATE TABLE dbo.Customer
(
    CustomerId INT IDENTITY(1,1) CONSTRAINT PK_Customer PRIMARY KEY,
    FirstName  NVARCHAR(50)  NOT NULL,
    LastName   NVARCHAR(50)  NOT NULL,
    Email      NVARCHAR(255) NOT NULL,
    CreatedAt  DATETIME      NOT NULL CONSTRAINT DF_Customer_CreatedAt DEFAULT (GETDATE()),
    CONSTRAINT UQ_Customer_Email UNIQUE (Email)
);
GO

-- Catalog of items that can be sold
CREATE TABLE dbo.Product
(
    ProductId   INT IDENTITY(1,1) CONSTRAINT PK_Product PRIMARY KEY,
    Name        NVARCHAR(100) NOT NULL,
    Category    NVARCHAR(50)  NULL,
    UnitPrice   DECIMAL(10,2) NOT NULL,
    IsActive    BIT           NOT NULL CONSTRAINT DF_Product_IsActive DEFAULT (1),
    CreatedAt   DATETIME      NOT NULL CONSTRAINT DF_Product_CreatedAt DEFAULT (GETDATE())
);
GO

-- Order header tying a customer and date to detail lines
CREATE TABLE dbo.SalesOrder
(
    OrderId     INT IDENTITY(1,1) CONSTRAINT PK_SalesOrder PRIMARY KEY,
    CustomerId  INT           NOT NULL,
    OrderDate   DATETIME      NOT NULL CONSTRAINT DF_SalesOrder_OrderDate DEFAULT (GETDATE()),
    Status      NVARCHAR(20)  NOT NULL CONSTRAINT DF_SalesOrder_Status DEFAULT ('Pending'),
    CONSTRAINT FK_SalesOrder_Customer FOREIGN KEY (CustomerId)
        REFERENCES dbo.Customer (CustomerId)
);
GO

-- Order detail lines, one per product and quantity
CREATE TABLE dbo.OrderItem
(
    OrderItemId INT IDENTITY(1,1) CONSTRAINT PK_OrderItem PRIMARY KEY,
    OrderId     INT            NOT NULL,
    ProductId   INT            NOT NULL,
    Quantity    INT            NOT NULL CHECK (Quantity > 0),
    UnitPrice   DECIMAL(10,2)  NOT NULL,
    CONSTRAINT FK_OrderItem_Order FOREIGN KEY (OrderId)
        REFERENCES dbo.SalesOrder (OrderId),
    CONSTRAINT FK_OrderItem_Product FOREIGN KEY (ProductId)
        REFERENCES dbo.Product (ProductId)
);
GO

-- Helpful lookup indexes for join performance
CREATE INDEX IX_OrderItem_OrderId ON dbo.OrderItem (OrderId);
CREATE INDEX IX_OrderItem_ProductId ON dbo.OrderItem (ProductId);
GO

-- Minimal log table for SQL Agent job runs
CREATE TABLE dbo.JobExecutionLog
(
    ExecutionId  INT IDENTITY(1,1) CONSTRAINT PK_JobExecutionLog PRIMARY KEY,
    JobName      NVARCHAR(128) NOT NULL,
    RunAt        DATETIME      NOT NULL CONSTRAINT DF_JobExecutionLog_RunAt DEFAULT (GETDATE()),
    RowsAffected INT           NULL,
    Notes        NVARCHAR(4000) NULL
);
GO
