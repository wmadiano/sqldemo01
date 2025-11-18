USE DemoRetailDb;
GO

IF OBJECT_ID('dbo.ufn_GetOrderTotal', 'FN') IS NOT NULL
    DROP FUNCTION dbo.ufn_GetOrderTotal;
GO

-- Returns the monetary total for a given order
CREATE FUNCTION dbo.ufn_GetOrderTotal
(
    @OrderId INT
)
RETURNS DECIMAL(18,2)
AS
BEGIN
    DECLARE @Total DECIMAL(18,2);

    SELECT @Total = SUM(oi.Quantity * oi.UnitPrice)
    FROM dbo.OrderItem AS oi
    WHERE oi.OrderId = @OrderId;

    RETURN ISNULL(@Total, 0.00);
END;
GO
