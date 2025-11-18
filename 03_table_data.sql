USE DemoRetailDb;
GO

SET NOCOUNT ON;

-- Reset data so the demo can be re-run
DELETE FROM dbo.OrderItem;
DELETE FROM dbo.SalesOrder;
DELETE FROM dbo.Product;
DELETE FROM dbo.Customer;
DELETE FROM dbo.JobExecutionLog;
GO

-- Seed customers
INSERT INTO dbo.Customer (FirstName, LastName, Email)
VALUES
    ('John',  'Doe',   'john.doe@example.com'),
    ('Jane',  'Smith', 'jane.smith@example.com'),
    ('Priya', 'Patel', 'priya.patel@example.com');
GO

-- Seed products
INSERT INTO dbo.Product (Name, Category, UnitPrice)
VALUES
    ('Laptop',   'Electronics', 999.99),
    ('Monitor',  'Electronics', 199.99),
    ('Keyboard', 'Accessories', 49.99),
    ('Mouse',    'Accessories', 29.99);
GO

DECLARE @OrderId1 INT, @OrderId2 INT;

-- Completed order with multiple items
INSERT INTO dbo.SalesOrder (CustomerId, OrderDate, Status)
VALUES (1, '2012-05-01', 'Completed');
SET @OrderId1 = SCOPE_IDENTITY();

INSERT INTO dbo.OrderItem (OrderId, ProductId, Quantity, UnitPrice)
VALUES
    (@OrderId1, 1, 1, 999.99),
    (@OrderId1, 2, 2, 199.99);

-- Pending order for a different customer
INSERT INTO dbo.SalesOrder (CustomerId, OrderDate, Status)
VALUES (2, '2012-06-15', 'Pending');
SET @OrderId2 = SCOPE_IDENTITY();

INSERT INTO dbo.OrderItem (OrderId, ProductId, Quantity, UnitPrice)
VALUES
    (@OrderId2, 3, 1, 49.99),
    (@OrderId2, 4, 2, 29.99);
GO
