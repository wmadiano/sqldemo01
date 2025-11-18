# SQL Server 2012 Demo Walkthrough (Retail Orders)

## Flow
1. Create database
2. Build tables + indexes
3. Seed data
4. Create view
5. Create function
6. Create stored procedures (order creation + agent job)
7. Run demo queries and proc calls
8. Show ERD

## 1) Database (`01_database.sql`)
- Drops/creates `DemoRetailDb`, sets `NOCOUNT`.
- Run as first script in SSMS.

## 2) Tables (`02_table.sql`)
- Drops existing objects for reruns.
- Creates:
  - `Customer` (people placing orders; unique email).
  - `Product` (catalog; active flag).
  - `SalesOrder` (order header with status).
  - `OrderItem` (order details with FK to order/product).
  - `JobExecutionLog` (simple agent/job log table).
- Adds helpful indexes on `OrderItem` joins.

## 3) Seed data (`03_table_data.sql`)
- Clears data for a fresh run.
- Inserts 3 customers, 4 products.
- Adds two starter orders (one Completed, one Pending) with items.
- Clears the job log.

## 4) View (`04_view.sql`)
- `vCustomerOrderOverview`: rollup of orders with customer name, item count, and total (via OUTER APPLY).

## 5) Function (`05_function.sql`)
- `ufn_GetOrderTotal(@OrderId)`: returns monetary total for an order.

## 6) Stored procedures (`06_procedure.sql`)
- TVP: `OrderItemListType`.
- `usp_CreateOrder`: validates customer/products, inserts order + items, returns summary with total.
- `usp_CancelStalePendingOrders`: SQL Agent-friendly job; cancels pending orders older than cutoff (default 7 days), logs run to `JobExecutionLog`, returns rows cancelled.

## 7) Demo executions (`07_sampe_executions.sql`)
Run after 01–06 are executed:
- Show base data: customers, products, view output.
- Show function usage per order.
- Call `usp_CreateOrder` with a TVP to add a new order for Priya; reselect view to confirm.
- Call `usp_CancelStalePendingOrders @CutoffDate='2012-06-20', @JobName='Demo Cancel Stale Orders'`; then select from `JobExecutionLog`.

## 8) ERD
- `erd.png` image for visualization (plus mermaid in `erd.md`).

## Suggested talking points while running
- Schema layers: tables → view → function → procedures → job logging.
- Rerunnable scripts (object drops + data resets) help demos stay clean.
- TVP pattern for bulk line items in a single call.
- Job pattern: agent calls a proc that does work, records rowcount + notes.
