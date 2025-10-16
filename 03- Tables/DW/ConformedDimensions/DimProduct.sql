/* ======================================================================
   Purpose
   -------
   Build a detailed product view enriched with:
     • Descriptive flags (Make vs. Buy, Finished Goods)
     • Human-friendly mappings for ProductLine, Class, Style
     • Unit measure names for weight/size
     • Model metadata and product photos

   Notes
   -----
   - Joins pull in UnitMeasure, ProductModel, and ProductPhoto details.
   ====================================================================== */

WITH cte_product_details AS (
    SELECT
        /* -------------------------
           Core product identifiers
           ------------------------- */
        p.ProductID,
        p.[Name]            AS ProductName,
        p.ProductNumber,

        /* -------------------------
           Sourcing / disposition
           ------------------------- */
        CASE 
            WHEN p.MakeFlag = 0 THEN 'IsPurchased'
            WHEN p.MakeFlag = 1 THEN 'IsManufactured' 
            ELSE 'Unknown'
        END                 AS ProductMake,

        CASE 
            WHEN p.FinishedGoodsFlag = 0 THEN 'IsNotSalable'
            WHEN p.FinishedGoodsFlag = 1 THEN 'IsSalable'
            ELSE 'Unknown'
        END                 AS ProductFinishedGoods,

        /* -------------------------
           Physical & price details
           ------------------------- */
        p.Color,
        p.SafetyStockLevel,
        p.ReorderPoint,
        p.StandardCost,
        p.ListPrice,
        p.Size,
        p.[Weight],

        /* -------------------------
           Units & model references
           ------------------------- */
        um_w.[Name]         AS WeightUnit,
        um_s.[Name]         AS SizeUnit,
        pm.[Name]           AS ProductModel,

        /* -------------------------
           Manufacturing metadata
           ------------------------- */
        p.DaysToManufacture,
        p.WeightUnitMeasureCode,

        /* -------------------------
           ProductLine, Class, Style maps
           ------------------------- */
        CASE 
            WHEN p.ProductLine = 'R' THEN 'Road'
            WHEN p.ProductLine = 'M' THEN 'Mountain'
            WHEN p.ProductLine = 'T' THEN 'Touring'
            WHEN p.ProductLine = 'S' THEN 'Standard'
            ELSE NULL
        END                 AS ProductLine,

        CASE 
            WHEN p.Class = 'H' THEN 'High'
            WHEN p.Class = 'M' THEN 'Medium'
            WHEN p.Class = 'L' THEN 'Low'
            ELSE NULL
        END                 AS Class,

        CASE 
            WHEN p.Style = 'W' THEN 'Women'
            WHEN p.Style = 'M' THEN 'Men'
            WHEN p.Style = 'U' THEN 'Universal'
            ELSE NULL
        END                 AS Style,

        /* -------------------------
           Categorization & lifecycle
           ------------------------- */
        p.ProductSubcategoryID,
        p.SellStartDate,
        p.SellEndDate,
        p.DiscontinuedDate,

        /* -------------------------
           Photo assets
           ------------------------- */
        ph.ThumbNailPhoto,
        ph.LargePhoto

    FROM Production.Product                  AS p

    -- Unit names for weight/size
    LEFT JOIN Production.UnitMeasure         AS um_w
        ON p.WeightUnitMeasureCode = um_w.UnitMeasureCode
    LEFT JOIN Production.UnitMeasure         AS um_s
        ON p.SizeUnitMeasureCode = um_s.UnitMeasureCode

    -- Product photos (optionally filter to primary)
    LEFT JOIN Production.ProductProductPhoto AS ppp
        ON p.ProductID = ppp.ProductID
        -- OPTIONAL: keep only primary photo
        -- AND ppp.[Primary] = 1
    LEFT JOIN Production.ProductPhoto        AS ph
        ON ppp.ProductPhotoID = ph.ProductPhotoID

    -- Product model
    LEFT JOIN Production.ProductModel        AS pm
        ON p.ProductModelID = pm.ProductModelID
)

-- Final output
SELECT *
FROM cte_product_details;
