/* ======================================================================
   Purpose
   -------
   Retrieve detailed Bill of Materials (BOM) information including:
     - Product assemblies, components, and their quantities
     - Associated unit of measure and production location
     - Component product names

   Notes
   -----
   - Data sourced from AdventureWorks2022 Production schema.
   - Includes LEFT JOINs to UnitMeasure, ProductInventory, and Product.
   ====================================================================== */

SELECT
    [BillOfMaterialsID],             -- Unique identifier for the BOM record
    [ProductAssemblyID],             -- ID of the assembled (parent) product
    [ComponentID],                   -- ID of the component (child) product
    p.Name AS BOMName,               -- Name of the component product
    l.LocationID,                    -- Location ID where component is stored
    u.Name AS UnitMeasure,           -- Unit of measure for component quantity
    [BOMLevel],                      -- Level in BOM hierarchy (1 = top-level)
    [PerAssemblyQty]                 -- Quantity of component per assembly

FROM [AdventureWorks2022].[Production].[BillOfMaterials] AS b

-- Join to get unit of measure details
LEFT JOIN Production.UnitMeasure AS u
    ON b.UnitMeasureCode = u.UnitMeasureCode

-- Join to get location information for the component
LEFT JOIN Production.ProductInventory AS l
    ON b.ComponentID = l.ProductID

-- Join to get component product name
LEFT JOIN Production.Product AS p
    ON b.ComponentID = p.ProductID;
