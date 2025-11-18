USE DemoRetailDb;
GO

IF OBJECT_ID('dbo.vCustomerOrderOverview', 'V') IS NOT NULL
    DROP VIEW dbo.vCustomerOrderOverview;
GO

-- Read-friendly rollup of orders with totals
CREATE VIEW dbo.vCustomerOrderOverview
AS
SELECT
    o.OrderId,
    c.CustomerId,
    c.FirstName + ' ' + c.LastName AS CustomerName,
    o.OrderDate,
    o.Status,
    ISNULL(summary.ItemCount, 0) AS ItemCount,
    ISNULL(summary.TotalAmount, 0.00) AS TotalAmount
FROM dbo.SalesOrder AS o
INNER JOIN dbo.Customer AS c
    ON o.CustomerId = c.CustomerId
OUTER APPLY
(
    SELECT
        SUM(oi.Quantity) AS ItemCount,
        SUM(oi.Quantity * oi.UnitPrice) AS TotalAmount
    FROM dbo.OrderItem AS oi
    WHERE oi.OrderId = o.OrderId
) AS summary;
GO
