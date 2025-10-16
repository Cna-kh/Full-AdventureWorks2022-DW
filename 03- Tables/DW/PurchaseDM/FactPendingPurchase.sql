/* ======================================================================
   Purpose
   -------
   Retrieve details of all *pending* purchase orders (Status = 1),
   including:
     • Product, vendor, and shipping details
     • Tax and freight cost calculations
     • Quantity and order dates
     • Vendor lead time and standard pricing information

   Notes
   -----
   - poh.Status = 1 corresponds to "Pending" purchase orders.
   - Freight cost depends on product weight unit and ship rate.
   - Tax rate is derived from SalesTaxRate joined by StateProvince.
   ====================================================================== */


-- ===========================================================
-- 1. Pending Purchase Orders
-- ===========================================================
WITH PurchasePending AS (
    SELECT
        pod.PurchaseOrderID,
        pod.PurchaseOrderDetailID,
        poh.RevisionNumber,
        e.NationalIDNumber,          -- Employee responsible for order
        poh.VendorID,
        poh.ShipMethodID,

        -- Quantities and pricing
        pod.OrderQty,
        pod.ProductID,
        pod.UnitPrice,
        pod.LineTotal,

        -- Tax calculation (based on state tax rate)
        pod.LineTotal * str.TaxRate / 100 AS TaxAmount,

        sm.ShipRate,

        /* ------------------------------------------------------
           Freight calculation:
           - LB : ShipBase + (ShipRate × Weight × Qty / 100)
           - G  : Convert grams to pounds, then apply ShipRate
           - NULL: Default ShipBase only
        ------------------------------------------------------ */
        CASE
            WHEN pr.WeightUnitMeasureCode = 'LB'
                THEN (sm.ShipBase + sm.ShipRate / 100 * pr.Weight * pod.OrderQty)
            WHEN pr.WeightUnitMeasureCode = 'G'
                THEN (sm.ShipBase + sm.ShipRate * 0.0022046226 * pr.Weight)
            WHEN pr.WeightUnitMeasureCode IS NULL
                THEN sm.ShipBase
        END AS Freight,

        -- Quantities after receipt
        pod.ReceivedQty,
        pod.RejectedQty,
        pod.StockedQty,

        -- Order and shipping dates
        poh.OrderDate,
        poh.ShipDate,
        pod.DueDate

    FROM Purchasing.PurchaseOrderHeader AS poh
    LEFT JOIN Purchasing.PurchaseOrderDetail AS pod
        ON poh.PurchaseOrderID = pod.PurchaseOrderID
    LEFT JOIN Purchasing.ShipMethod AS sm
        ON poh.ShipMethodID = sm.ShipMethodID
    LEFT JOIN Purchasing.Vendor AS v
        ON poh.VendorID = v.BusinessEntityID
    LEFT JOIN Person.BusinessEntity AS be
        ON v.BusinessEntityID = be.BusinessEntityID
    LEFT JOIN Person.BusinessEntityAddress AS bea
        ON be.BusinessEntityID = bea.BusinessEntityID
    LEFT JOIN Person.Address AS addr
        ON bea.AddressID = addr.AddressID
    LEFT JOIN Person.StateProvince AS sp
        ON addr.StateProvinceID = sp.StateProvinceID
    LEFT JOIN Sales.SalesTaxRate AS str
        ON sp.StateProvinceID = str.StateProvinceID
    LEFT JOIN Production.Product AS pr
        ON pod.ProductID = pr.ProductID
    LEFT JOIN HumanResources.Employee AS e
        ON poh.EmployeeID = e.BusinessEntityID

    WHERE poh.Status = 1   -- Pending purchase orders
)

-- ===========================================================
-- 2. Final Output with ProductVendor Details
-- ===========================================================
SELECT
    pls.*,                     -- All columns from pending purchase orders
    pv.AverageLeadTime,         -- Vendor lead time
    pv.StandardPrice            -- Vendor standard product price
FROM PurchasePending AS pls
LEFT JOIN Purchasing.ProductVendor AS pv
    ON pls.ProductID = pv.ProductID
   AND pls.VendorID  = pv.BusinessEntityID;
