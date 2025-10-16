/* ======================================================================
   Purpose
   -------
   Retrieve mapping between Sales Orders and their associated Sales Reasons.

   Includes:
     • SalesOrderID → links each order to a reason for the sale
     • SalesReasonID → categorizes motivation behind the purchase
     • ModifiedDate → tracks when the relationship was last updated

   Notes
   -----
   - This is a bridge (many-to-many) table connecting:
       Sales.SalesOrderHeader  ↔  Sales.SalesReason
   - Useful for marketing and sales analysis (e.g., sales influenced by promotion type).
   ====================================================================== */

SELECT
    [SalesOrderID],     -- Unique order reference
    [SalesReasonID],    -- Associated sales reason category
    [ModifiedDate]      -- Last modification timestamp
FROM [AdventureWorks2022].[Sales].[SalesOrderHeaderSalesReason];
