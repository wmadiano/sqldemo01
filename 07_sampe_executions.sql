-- Run these statements in order after executing 01-06.
USE DemoRetailDb;
GO

-- Inspect base data
SELECT * FROM dbo.Customer;
SELECT * FROM dbo.Product;
SELECT * FROM dbo.vCustomerOrderOverview ORDER BY OrderId;
GO

-- Show the scalar function in action
SELECT
    o.OrderId,
    dbo.ufn_GetOrderTotal(o.OrderId) AS CalculatedTotal
FROM dbo.SalesOrder AS o
ORDER BY o.OrderId;
GO

-- Place a new order using the stored procedure and table-valued parameter
DECLARE @NewItems dbo.OrderItemListType;
INSERT INTO @NewItems (ProductId, Quantity) VALUES
    (1, 1),  -- Laptop
    (4, 2);  -- Mouse

EXEC dbo.usp_CreateOrder
    @CustomerId = 3,                 -- Priya Patel
    @OrderDate  = '2012-07-01',
    @Items      = @NewItems;
GO

-- Verify the new order appears with totals
SELECT * FROM dbo.vCustomerOrderOverview ORDER BY OrderId;
GO

-- Demo of SQL Agent-friendly job proc: cancel stale pending orders and log the run
EXEC dbo.usp_CancelStalePendingOrders @CutoffDate = '2012-06-20', @JobName = 'Demo Cancel Stale Orders';
SELECT * FROM dbo.JobExecutionLog ORDER BY ExecutionId DESC;
GO
