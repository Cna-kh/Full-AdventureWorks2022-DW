/* ======================================================================
   Purpose
   -------
   Enrich Sales Order data for salesperson-driven transactions.
   Combines SalesOrderHeader, SalesOrderDetail, Product, Employee, and
   tax data to compute:
     • Freight cost based on product weight and ship method
     • Tax amount based on state sales tax (TaxType = 2)
     • Includes key business attributes for each order line

   Notes
   -----
   - Freight = ShipBase + (ShipBase × ShipRate × Weight × OrderQty)
   - 1 gram (G) = 0.0022046226 pounds (LB)
   - Restricts to orders handled by assigned salespersons
   ====================================================================== */

-- ===========================================================
-- 1. Reference CTE: State-level Sales Tax (TaxType = 2)
-- ===========================================================
WITH SalesTax AS (
    SELECT 
        StateProvinceID, 
        TaxRate
    FROM Sales.SalesTaxRate
    WHERE TaxType = 2
)

-- ===========================================================
-- 2. Enriched Sales Order Details
-- ===========================================================
SELECT
    sod.SalesOrderID,             -- Order header ID
    sod.SalesOrderDetailID,       -- Unique line item ID
    soh.SalesOrderNumber,         -- Human-readable order number
    soh.PurchaseOrderNumber,      -- Purchase order reference (if provided)
    soh.CustomerID,               -- Linked customer ID
    e.NationalIDNumber,           -- Salesperson's employee number
    soh.TerritoryID,              -- Sales territory identifier
    sod.ProductID,                -- Ordered product
    sod.SpecialOfferID,           -- Promotion or discount reference
    soh.CurrencyRateID,           -- Linked exchange rate ID
    sod.OrderQty,                 -- Quantity ordered
    sod.UnitPrice,                -- Unit sale price
    sod.UnitPriceDiscount,        -- Line-level discount
    sod.LineTotal,                -- Extended total (after discount)

    /* -------------------------------------------------------
       Freight Calculation Logic:
       - 'LB': Weight in pounds
       - 'G' : Convert grams → pounds (×0.0022046226)
       - NULL: Use base charge only
       ------------------------------------------------------- */
    CASE
        WHEN p.WeightUnitMeasureCode = 'LB'
            THEN (sm.ShipBase + sm.ShipBase * sm.ShipRate * p.Weight * sod.OrderQty)
        WHEN p.WeightUnitMeasureCode = 'G'
            THEN (sm.ShipBase + sm.ShipBase * sm.ShipRate * 0.0022046226 * p.Weight)
        WHEN p.WeightUnitMeasureCode IS NULL
            THEN sm.ShipBase
    END AS Freight,

    -- Compute tax amount based on line total × tax rate (%)
    sod.LineTotal * stx.TaxRate / 100 AS TaxAmount,

    -- Order timeline fields
    soh.OrderDate,
    soh.DueDate,
    soh.ShipDate

FROM Sales.SalesOrderHeader AS soh
LEFT JOIN Sales.SalesOrderDetail AS sod
    ON soh.SalesOrderID = sod.SalesOrderID
LEFT JOIN Production.Product AS p
    ON sod.ProductID = p.ProductID
LEFT JOIN Sales.SalesPerson AS sp
    ON soh.SalesPersonID = sp.BusinessEntityID
LEFT JOIN HumanResources.Employee AS e
    ON sp.BusinessEntityID = e.BusinessEntityID
LEFT JOIN Purchasing.ShipMethod AS sm
    ON soh.ShipMethodID = sm.ShipMethodID
LEFT JOIN Person.Address AS addr
    ON soh.BillToAddressID = addr.AddressID
LEFT JOIN Person.StateProvince AS st
    ON addr.StateProvinceID = st.StateProvinceID
LEFT JOIN SalesTax AS stx
    ON st.StateProvinceID = stx.StateProvinceID

-- Filter for salesperson-assigned transactions
WHERE soh.SalesPersonID IS NOT NULL;
