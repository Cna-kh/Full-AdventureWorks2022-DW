/* ======================================================================
   Purpose
   -------
   Retrieve details for *rejected* purchase orders (Status = 3),
   including:
     • Product, vendor, and shipping information
     • Tax and freight cost calculations
     • Received, rejected, and stocked quantities
     • Vendor lead time and standard pricing data

   Notes
   -----
   - poh.Status = 3 corresponds to "Rejected" purchase orders.
   - Freight cost depends on product weight unit and shipping rate.
   - Tax rate is based on state-level sales tax from SalesTaxRate.
   ====================================================================== */


-- ===========================================================
-- 1. Rejected Purchase Orders
-- ===========================================================
WITH PurchaseRejected AS (
    SELECT
        pod.PurchaseOrderID,
        pod.PurchaseOrderDetailID,
        poh.RevisionNumber,
        e.NationalIDNumber,            -- Employee who processed/rejected the PO
        poh.VendorID,
        poh.ShipMethodID,

        -- Product and cost details
        pod.OrderQty,
        pod.ProductID,
        pod.UnitPrice,
        pod.LineTotal,

        -- Tax calculation based on state tax rate
        pod.LineTotal * str.TaxRate / 100 AS TaxAmount,

        sm.ShipRate,

        /* ------------------------------------------------------
           Freight calculation:
           - LB : ShipBase + (ShipRate × Weight × Qty / 100)
           - G  : Convert grams to pounds, then apply ShipRate
           - NULL: Use ShipBase only
        ------------------------------------------------------ */
        CASE
            WHEN pr.WeightUnitMeasureCode = 'LB'
                THEN (sm.ShipBase + sm.ShipRate / 100 * pr.Weight * pod.OrderQty)
            WHEN pr.WeightUnitMeasureCode = 'G'
                THEN (sm.ShipBase + sm.ShipRate * 0.0022046226 * pr.Weight)
            WHEN pr.WeightUnitMeasureCode IS NULL
                THEN sm.ShipBase
        END AS Freight,

        -- Quantities received, rejected, and stocked
        pod.ReceivedQty,
        pod.RejectedQty,
        pod.StockedQty,

        -- Order and shipment timeline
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

    WHERE poh.Status = 3   -- Rejected purchase orders
)

-- ===========================================================
-- 2. Final Output: Add ProductVendor info
-- ===========================================================
SELECT
    pls.*,                      -- All rejected purchase order details
    pv.AverageLeadTime,          -- Vendor average lead time
    pv.StandardPrice             -- Vendor standard product price
FROM PurchaseRejected AS pls
LEFT JOIN Purchasing.ProductVendor AS pv
    ON pls.ProductID = pv.ProductID
   AND pls.VendorID  = pv.BusinessEntityID;
