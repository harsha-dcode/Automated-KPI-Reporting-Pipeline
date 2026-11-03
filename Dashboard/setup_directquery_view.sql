/* =====================================================================
   setup_directquery_view.sql

   Supporting SQL for the DirectQuery Power BI dashboard.

   Why this exists
   ---------------
   Power BI's built-in "auto date/time" hierarchy is implemented as a
   calculated table (DAX CALENDAR), and calculated tables are not
   supported in DirectQuery mode. A DirectQuery report therefore has no
   date hierarchy to put on a time axis.

   On top of that, sales.order_date is a DATETIME and Workflow 1 inserts
   rows every minute, so charting the raw column produces thousands of
   distinct points instead of a daily trend.

   The fix is to supply the date grain from SQL instead of from Power BI.
   Both objects below fold cleanly, so DirectQuery can push the
   aggregation down to SQL Server rather than pulling rows into the
   report.
   ===================================================================== */


/* ---------------------------------------------------------------------
   1. v_sales  --  the fact table for the dashboard

   Same columns as sales, plus a true DATE column for the time axis.
   --------------------------------------------------------------------- */
IF OBJECT_ID('v_sales', 'V') IS NOT NULL
    DROP VIEW v_sales;
GO

CREATE VIEW v_sales AS
SELECT
    order_id,
    order_date,
    CAST(order_date AS DATE)      AS order_day,
    DATEPART(HOUR, order_date)    AS order_hour,
    customer_name,
    product_name,
    quantity,
    price,
    revenue,
    region
FROM sales;
GO


/* ---------------------------------------------------------------------
   2. v_sales_daily  --  pre-aggregated daily trend

   Optional. Use this for the revenue-over-time line chart if the raw
   view feels slow: one row per day instead of one row per order.
   --------------------------------------------------------------------- */
IF OBJECT_ID('v_sales_daily', 'V') IS NOT NULL
    DROP VIEW v_sales_daily;
GO

CREATE VIEW v_sales_daily AS
SELECT
    CAST(order_date AS DATE) AS order_day,
    SUM(revenue)             AS daily_revenue,
    COUNT(order_id)          AS daily_orders,
    SUM(quantity)            AS daily_items,
    AVG(revenue)             AS daily_avg_order_value
FROM sales
GROUP BY CAST(order_date AS DATE);
GO


/* ---------------------------------------------------------------------
   3. Index to keep DirectQuery responsive

   DirectQuery sends a query to SQL Server on every visual interaction
   and on every automatic page refresh. Without an index on order_date
   each of those scans the whole sales table, and Workflow 1 is adding
   10 rows a minute.
   --------------------------------------------------------------------- */
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = 'IX_sales_order_date'
      AND object_id = OBJECT_ID('sales')
)
    CREATE INDEX IX_sales_order_date ON sales (order_date)
        INCLUDE (revenue, quantity, region, product_name, customer_name);
GO


/* ---------------------------------------------------------------------
   4. Checks -- run these before connecting Power BI
   --------------------------------------------------------------------- */

-- Should return rows, with order_day as a date and no time part.
SELECT TOP 5 order_day, order_date, revenue, region
FROM v_sales
ORDER BY order_date DESC;

-- Should return one row per day.
SELECT * FROM v_sales_daily ORDER BY order_day DESC;

-- Row count, so the DirectQuery figures can be sanity-checked.
SELECT COUNT(*) AS sales_rows FROM sales;
