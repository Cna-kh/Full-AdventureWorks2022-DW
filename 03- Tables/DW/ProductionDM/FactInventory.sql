/* ======================================================================
   Purpose
   -------
   Combine purchase, sales, and production transactions 
   from both TransactionHistory and TransactionHistoryArchive tables 
   to produce a unified view of product movements with locations and costs.

   Notes
   -----
   - Transaction types: 
        'P' → Purchase (positive quantity)
        'S' → Sales (negative quantity)
        'W' → Production (manufacturing output)
   ====================================================================== */


-- ============================================================
-- 1. Purchase & Sales Transactions (from both archive & live)
-- ============================================================
WITH TransactionsPS AS (  -- Purchase & Sales
    SELECT
        tha.TransactionID,
        tha.ProductID,
        tha.TransactionDate,

        -- Transaction Type Label
        CASE
            WHEN tha.TransactionType = 'P' THEN 'Purchase'
            WHEN tha.TransactionType = 'S' THEN 'Sales'
        END AS TransactionType,

        -- Negative Quantity for Sales
        CASE
            WHEN tha.TransactionType = 'S' THEN -tha.Quantity
            ELSE tha.Quantity
        END AS Quantity,

        tha.ActualCost
    FROM Production.TransactionHistoryArchive AS tha
    WHERE tha.TransactionType IN ('P', 'S')

    UNION ALL

    SELECT
        th.TransactionID,
        th.ProductID,
        th.TransactionDate,
        CASE
            WHEN th.TransactionType = 'P' THEN 'Purchase'
            WHEN th.TransactionType = 'S' THEN 'Sales'
        END AS TransactionType,
        CASE
            WHEN th.TransactionType = 'S' THEN -th.Quantity
            ELSE th.Quantity
        END AS Quantity,
        th.ActualCost
    FROM Production.TransactionHistory AS th
    WHERE th.TransactionType IN ('P', 'S')
),

-- ============================================================
-- 2. Product Storage Locations (filter only "storage" locations)
-- ============================================================
ProductStorage AS (
    SELECT
        pi.ProductID,
        pi.LocationID
    FROM Production.ProductInventory AS pi
    WHERE pi.LocationID IN (
        SELECT loc.LocationID
        FROM Production.Location AS loc
        WHERE loc.Name LIKE N'%storage%'
    )
),

-- ============================================================
-- 3. Attach LocationID (with fallback for missing)
-- ============================================================
TransactionsWithLocation AS (  -- add LocationID fallback (6 for +Qty, 7 for -Qty)
    SELECT
        t.TransactionID,
        t.ProductID,

        -- If missing LocationID, assign 6 for positive or 7 for negative transactions
        CASE
            WHEN t.Quantity < 0 AND ps.LocationID IS NULL THEN 7
            WHEN t.Quantity > 0 AND ps.LocationID IS NULL THEN 6
            ELSE ps.LocationID
        END AS LocationID,

        t.TransactionDate,
        t.TransactionType,
        t.Quantity,
        t.ActualCost
    FROM TransactionsPS AS t
    LEFT JOIN ProductStorage AS ps
        ON t.ProductID = ps.ProductID
),

-- ============================================================
-- 4. Production Transactions (Type 'W')
-- ============================================================
ProductionTransactions AS (  -- W = Production
    SELECT
        tha.TransactionID,
        tha.ProductID,
        tha.TransactionDate,
        CASE WHEN tha.TransactionType = 'W' THEN 'Production' END AS TransactionType,

        -- Keep quantity as positive (since it's manufacturing output)
        CASE WHEN tha.TransactionType = 'S' THEN -tha.Quantity ELSE tha.Quantity END AS Quantity,
        tha.ActualCost
    FROM Production.TransactionHistoryArchive AS tha
    WHERE tha.TransactionType = 'W'

    UNION ALL

    SELECT
        th.TransactionID,
        th.ProductID,
        th.TransactionDate,
        CASE WHEN th.TransactionType = 'W' THEN 'Production' END AS TransactionType,
        CASE WHEN th.TransactionType = 'S' THEN -th.Quantity ELSE th.Quantity END AS Quantity,
        th.ActualCost
    FROM Production.TransactionHistory AS th
    WHERE th.TransactionType = 'W'
),

-- ============================================================
-- 5. Add Cost and Location to Production Transactions
-- ============================================================
ProductionWithCostAndLocation AS (  -- attach LocationID and use StandardCost as ActualCost
    SELECT
        pt.TransactionID,
        pt.ProductID,

        -- Default LocationID = 6 if missing
        COALESCE(ps.LocationID, 6) AS LocationID,

        pt.TransactionDate,
        pt.TransactionType,
        pt.Quantity,

        -- Use StandardCost from Product table for production
        p.StandardCost AS ActualCost
    FROM ProductionTransactions AS pt
    LEFT JOIN Production.Product AS p
        ON pt.ProductID = p.ProductID
    LEFT JOIN ProductStorage AS ps
        ON pt.ProductID = ps.ProductID
)

-- ============================================================
-- 6. Final Combined Output (Purchase, Sales, and Production)
-- ============================================================
SELECT
    t.TransactionID,
    t.ProductID,
    t.LocationID,
    t.TransactionDate,
    t.TransactionType,
    t.Quantity,
    t.ActualCost
FROM TransactionsWithLocation AS t

UNION ALL

SELECT
    pw.TransactionID,
    pw.ProductID,
    pw.LocationID,
    pw.TransactionDate,
    pw.TransactionType,
    pw.Quantity,
    pw.ActualCost
FROM ProductionWithCostAndLocation AS pw;
