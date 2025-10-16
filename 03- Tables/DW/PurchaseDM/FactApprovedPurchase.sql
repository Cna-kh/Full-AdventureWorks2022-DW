/* ======================================================================
   Purpose
   -------
   Retrieve details for approved purchase orders, including:
     • Order lines, tax amount, freight calculation, and shipment details
     • Vendor and shipping method info
     • Product and employee references
     • Additional vendor pricing (lead time, standard price)

   Notes
   -----
   - poh.Status = 2 indicates "Approved" purchase orders.
   - Freight is dynamically calculated based on weight units and ship rate.
   ====================================================================== */


-- ===========================================================
-- 1. Approved Purchase Orders with full details
-- ===========================================================
WITH Purchase_Approved AS (
    SELECT
        pod.PurchaseOrderID,
        pod.PurchaseOrderDetailID,
        poh.RevisionNumber,
        e.NationalIDNumber,                 -- Employee who approved the PO
        poh.VendorID,
        poh.ShipMethodID,

        -- Quantities and pricing
        pod.OrderQty,
        pod.ProductID,
        pod.UnitPrice,
        pod.LineTotal,

        -- Compute tax based on SalesTaxRate
        pod.LineTotal * str.TaxRate / 100 AS TaxAmount,

        sm.ShipRate,

        /* ------------------------------------------------------
           Freight calculation rules:
           - LB: ShipBase + (ShipRate × weight × quantity / 100)
           - G : Convert grams → pounds, then apply ShipRate
           - NULL: Default to ShipBase
        ------------------------------------------------------ */
        CASE
            WHEN pr.WeightUnitMeasureCode = 'LB'
                THEN (sm.ShipBase + sm.ShipRate / 100 * pr.Weight * pod.OrderQty)
            WHEN pr.WeightUnitMeasureCode = 'G'
                THEN (sm.ShipBase + sm.ShipRate * 0.0022046226 * pr.Weight)
            WHEN pr.WeightUnitMeasureCode IS NULL
                THEN sm.ShipBase
        END AS Freight,

        -- Quantity outcomes
        pod.ReceivedQty,
        pod.RejectedQty,
        pod.StockedQty,

        -- Dates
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

    WHERE poh.Status = 2   -- Only approved purchase orders
)

-- ===========================================================
-- 2. Final Output with ProductVendor info
-- ===========================================================
SELECT
    pls.*,                      -- All columns from CTE
    pv.AverageLeadTime,          -- Vendor-specific lead time for product
    pv.StandardPrice             -- Vendor standard purchase price
FROM Purchase_Approved AS pls
LEFT JOIN Purchasing.ProductVendor AS pv
    ON pls.ProductID = pv.ProductID
   AND pls.VendorID  = pv.BusinessEntityID;
