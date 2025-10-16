/* ======================================================================
   Purpose
   -------
   Retrieve details of all completed purchase orders (Status = 4), 
   including tax, freight, quantities, and shipment details, 
   with additional vendor data such as lead time and standard price.

   Notes
   -----
   - poh.Status = 4 indicates a "Completed" purchase order.
   - Freight calculation is based on weight unit and ship method rates.
   - Tax rate joined from SalesTaxRate by matching StateProvinceID.
   ====================================================================== */


-- ===========================================================
-- 1. Completed Purchase Orders with Details
-- ===========================================================
WITH Purchase_Compeleted AS (
    SELECT
        pod.PurchaseOrderID,
        pod.PurchaseOrderDetailID,
        e.NationalIDNumber,            -- Employee who managed or completed the PO
        poh.VendorID,
        poh.ShipMethodID,

        -- Quantity and cost details
        pod.OrderQty,
        pod.ProductID,
        pod.UnitPrice,
        pod.LineTotal,

        -- Tax calculation using state-level tax rate
        pod.LineTotal * str.TaxRate / 100 AS TaxAmount,

        sm.ShipRate,

        /* ------------------------------------------------------
           Freight calculation:
           - LB : ShipBase + (ShipRate × Weight × Qty / 100)
           - G  : Convert grams → pounds, then apply ShipRate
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

        -- Receipt and stock metrics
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

    WHERE poh.Status = 4   -- Completed purchase orders
)

-- ===========================================================
-- 2. Final Output: Merge with ProductVendor details
-- ===========================================================
SELECT
    pl.*,                       -- All fields from completed purchase orders
    pv.AverageLeadTime,          -- Vendor’s average lead time
    pv.StandardPrice             -- Vendor’s standard product price
FROM Purchase_Compeleted AS pl
LEFT JOIN Purchasing.ProductVendor AS pv
    ON pl.ProductID = pv.ProductID
   AND pl.VendorID  = pv.BusinessEntityID;
