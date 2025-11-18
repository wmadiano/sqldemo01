USE DemoRetailDb;
GO

IF OBJECT_ID('dbo.usp_CreateOrder', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_CreateOrder;
GO

IF OBJECT_ID('dbo.usp_CancelStalePendingOrders', 'P') IS NOT NULL
    DROP PROCEDURE dbo.usp_CancelStalePendingOrders;
GO

IF EXISTS (SELECT 1 FROM sys.types WHERE is_table_type = 1 AND name = 'OrderItemListType')
    DROP TYPE dbo.OrderItemListType;
GO

-- Table-valued parameter to pass order items
CREATE TYPE dbo.OrderItemListType AS TABLE
(
    ProductId INT NOT NULL,
    Quantity  INT NOT NULL CHECK (Quantity > 0)
);
GO

-- Creates an order with items, validates inputs, and returns a summary
CREATE PROCEDURE dbo.usp_CreateOrder
(
    @CustomerId INT,
    @OrderDate  DATETIME = NULL,
    @Items      dbo.OrderItemListType READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    -- Basic validations up front
    IF NOT EXISTS (SELECT 1 FROM dbo.Customer WHERE CustomerId = @CustomerId)
    BEGIN
        RAISERROR('Customer %d was not found.', 16, 1, @CustomerId);
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM @Items)
    BEGIN
        RAISERROR('At least one order item is required.', 16, 1);
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM @Items AS i
        LEFT JOIN dbo.Product AS p ON i.ProductId = p.ProductId
        WHERE p.ProductId IS NULL
    )
    BEGIN
        RAISERROR('One or more products do not exist.', 16, 1);
        RETURN;
    END

    IF EXISTS
    (
        SELECT 1
        FROM @Items AS i
        INNER JOIN dbo.Product AS p ON i.ProductId = p.ProductId
        WHERE p.IsActive = 0
    )
    BEGIN
        RAISERROR('Inactive products cannot be ordered.', 16, 1);
        RETURN;
    END

    BEGIN TRANSACTION;

    DECLARE @NewOrderId INT;

    INSERT INTO dbo.SalesOrder (CustomerId, OrderDate, Status)
    VALUES (@CustomerId, ISNULL(@OrderDate, GETDATE()), 'Pending');

    SET @NewOrderId = SCOPE_IDENTITY();

    INSERT INTO dbo.OrderItem (OrderId, ProductId, Quantity, UnitPrice)
    SELECT
        @NewOrderId,
        i.ProductId,
        i.Quantity,
        p.UnitPrice
    FROM @Items AS i
    INNER JOIN dbo.Product AS p ON i.ProductId = p.ProductId;

    COMMIT TRANSACTION;

    -- Return handy details for the caller
    SELECT
        OrderId     = @NewOrderId,
        CustomerId  = @CustomerId,
        OrderDate   = (SELECT OrderDate FROM dbo.SalesOrder WHERE OrderId = @NewOrderId),
        OrderTotal  = dbo.ufn_GetOrderTotal(@NewOrderId);
END;
GO

-- SQL Agent-friendly job to cancel stale pending orders and log the run
CREATE PROCEDURE dbo.usp_CancelStalePendingOrders
(
    @CutoffDate DATETIME = NULL,     -- default: 7 days ago
    @JobName    NVARCHAR(128) = 'Nightly Cancel Stale Orders'
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EffectiveCutoff DATETIME = ISNULL(@CutoffDate, DATEADD(DAY, -7, GETDATE()));
    DECLARE @Rows INT;

    BEGIN TRANSACTION;

    UPDATE dbo.SalesOrder
    SET Status = 'Cancelled'
    WHERE Status = 'Pending'
      AND OrderDate < @EffectiveCutoff;

    SET @Rows = @@ROWCOUNT;

    INSERT INTO dbo.JobExecutionLog (JobName, RowsAffected, Notes)
    VALUES (@JobName, @Rows, CONCAT('Cancelled pending orders older than ', CONVERT(VARCHAR(19), @EffectiveCutoff, 126)));

    COMMIT TRANSACTION;

    SELECT JobRunId = SCOPE_IDENTITY(), RowsCancelled = @Rows, CutoffUsed = @EffectiveCutoff;
END;
GO
