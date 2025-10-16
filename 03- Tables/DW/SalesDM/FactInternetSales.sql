/* ======================================================================
   Purpose
   -------
   Enrich each sales order line with freight and tax calculations.

   Includes:
     • Freight = ShipMethod(ShipBase, ShipRate) × product weight (LB or G→LB) × OrderQty
     • TaxAmount = LineTotal × State-level sales tax (TaxType = 2)
     • Currency rate and product attributes joined for context

   Notes
   -----
   - Weight conversion: 1 gram = 0.0022046226 pounds
   - ShipBase acts as a base freight charge
   - Restricts to orders with NULL SalesPersonID (online or unassigned sales)
   ====================================================================== */

-- ===========================================================
-- 1. Reference CTE: State-level sales tax (TaxType = 2)
-- ===========================================================
WITH cte_state_sales_tax AS (
    SELECT 
        StateProvinceID, 
        TaxRate
    FROM Sales.SalesTaxRate
    WHERE TaxType = 2
)

-- ===========================================================
-- 2. Enriched Sales Order Lines
-- ===========================================================
SELECT
    s1.SalesOrderID,
    s1.SalesOrderDetailID,
    s.SalesOrderNumber,
    s.CustomerID,
    s.TerritoryID,
    s1.ProductID,
    s1.SpecialOfferID,
    c.CurrencyRateID,
    s1.OrderQty,
    s1.UnitPrice,
    s1.UnitPriceDiscount,
    s1.LineTotal,

    /* -------------------------------------------------------
       Freight Calculation:
       - 'LB' : Weight in pounds
       - 'G'  : Convert grams → pounds (×0.0022046226)
       - NULL : Use ShipBase only
       ------------------------------------------------------- */
    CASE
        WHEN p.WeightUnitMeasureCode = 'LB'
            THEN (s7.ShipBase + s7.ShipBase * s7.ShipRate * p.[Weight] * s1.OrderQty)
        WHEN p.WeightUnitMeasureCode = 'G'
            THEN (s7.ShipBase + s7.ShipBase * s7.ShipRate * 0.0022046226 * p.[Weight] * s1.OrderQty)
        WHEN p.WeightUnitMeasureCode IS NULL
            THEN s7.ShipBase
    END AS Freight,

    /* -------------------------------------------------------
       TaxAmount:
       LineTotal × (TaxRate / 100)
       ------------------------------------------------------- */
    s1.LineTotal * tax.TaxRate / 100.0 AS TaxAmount,

    c.AverageRate,
    s.OrderDate,
    s.DueDate,
    s.ShipDate,
    tax.TaxRate

FROM Sales.SalesOrderHeader AS s
LEFT JOIN Sales.SalesOrderDetail AS s1
    ON s1.SalesOrderID = s.SalesOrderID
LEFT JOIN Production.Product AS p
    ON p.ProductID = s1.ProductID
LEFT JOIN Sales.CurrencyRate AS c
    ON c.CurrencyRateID = s.CurrencyRateID
LEFT JOIN Purchasing.ShipMethod AS s7
    ON s7.ShipMethodID = s.ShipMethodID
LEFT JOIN Person.Address AS a
    ON a.AddressID = s.BillToAddressID
LEFT JOIN Person.StateProvince AS s4
    ON s4.StateProvinceID = a.StateProvinceID
LEFT JOIN cte_state_sales_tax AS tax
    ON tax.StateProvinceID = s4.StateProvinceID

-- Only include sales orders without an assigned salesperson
WHERE s.SalesPersonID IS NULL;
