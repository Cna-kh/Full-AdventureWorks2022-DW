/* ======================================================================
   Purpose
   -------
   Combine Work Orders, Work Order Routing, and Bill of Materials (BOM)
   data to calculate:
     - Total component quantities (BOM * OrderQty)
     - Total scrapped quantities
     - Cost and resource hour allocation per location
   ====================================================================== */

-- ===========================
-- 1. Work Orders + Routing
-- ===========================
WITH WorkOrders AS (
    SELECT
        w.OrderQty,
        w.StockedQty,
        w.ScrappedQty,
        w.ScrapReasonID,
        w.WorkOrderID,
        w.ProductID,
        wor.OperationSequence,
        wor.LocationID,

        -- Handle NULL date fields by falling back to base WorkOrder dates
        ISNULL(wor.ScheduledStartDate, w.StartDate) AS ScheduledStartDate,
        ISNULL(wor.ScheduledEndDate,   w.EndDate)   AS ScheduledEndDate,
        ISNULL(wor.ActualStartDate,    w.StartDate) AS ActualStartDate,
        ISNULL(wor.ActualEndDate,      w.EndDate)   AS ActualEndDate,

        wor.ActualResourceHrs,
        wor.PlannedCost,
        wor.ActualCost
    FROM Production.WorkOrder AS w
    RIGHT JOIN Production.WorkOrderRouting AS wor
        ON w.WorkOrderID = wor.WorkOrderID
),

-- ===========================
-- 2. Bill of Materials (BOM)
-- ===========================
BOMComponents AS (
    SELECT
        bom.BillOfMaterialsID,
        bom.ProductAssemblyID,
        bom.ComponentID,
        bom.PerAssemblyQty
    FROM Production.BillOfMaterials AS bom
),

-- ===========================
-- 3. BOM Inventory Locations
-- ===========================
BOMInventoryLocations AS (
    SELECT
        bc.BillOfMaterialsID,
        bc.ProductAssemblyID,
        bc.ComponentID,
        bc.PerAssemblyQty,
        pi.LocationID,
        l.Name AS LocationName
    FROM BOMComponents AS bc
    LEFT JOIN Production.ProductInventory AS pi
        ON bc.ComponentID = pi.ProductID
    LEFT JOIN Production.Location AS l
        ON pi.LocationID = l.LocationID
    GROUP BY
        bc.ProductAssemblyID,
        bc.ComponentID,
        bc.PerAssemblyQty,
        pi.LocationID,
        l.Name,
        bc.BillOfMaterialsID
),

-- ===========================
-- 4. Aggregate WorkOrder + BOM Data
-- ===========================
WorkOrderBOMAgg AS (
    SELECT
        wo.WorkOrderID,
        ISNULL(wo.OperationSequence, 1) AS OperationSequence,
        wo.ProductID,
        bil.BillOfMaterialsID,
        wo.ScrapReasonID,
        wo.LocationID,

        -- Total required component quantity (BOM * order quantity)
        SUM(bil.PerAssemblyQty * wo.OrderQty) AS TotalBOMQty,

        -- Total scrapped component quantity
        SUM(ISNULL(bil.PerAssemblyQty, 1) * ISNULL(wo.ScrappedQty, 0)) AS TotalBOMScraped,

        -- Date and cost information
        wo.ScheduledStartDate,
        wo.ScheduledEndDate,
        wo.ActualStartDate,
        wo.ActualEndDate,

        -- Location count used to distribute cost/resources
        COUNT(wo.LocationID) OVER (PARTITION BY wo.LocationID) AS LocationCount,

        wo.ActualResourceHrs,
        wo.PlannedCost,
        wo.ActualCost
    FROM WorkOrders AS wo
    LEFT JOIN BOMInventoryLocations AS bil
        ON wo.LocationID = bil.LocationID
       AND wo.ProductID  = bil.ProductAssemblyID
    GROUP BY
        wo.WorkOrderID,
        wo.OperationSequence,
        wo.ProductID,
        wo.ScrapReasonID,
        wo.LocationID,
        wo.ScheduledStartDate,
        wo.ScheduledEndDate,
        wo.ActualStartDate,
        wo.ActualEndDate,
        wo.ActualResourceHrs,
        wo.PlannedCost,
        wo.ActualCost,
        bil.BillOfMaterialsID
)

-- ===========================
-- 5. Final Output
-- ===========================
SELECT
    WorkOrderID,
    OperationSequence,
    BillOfMaterialsID,
    ScrapReasonID,
    LocationID,
    TotalBOMQty,
    TotalBOMScraped,
    ScheduledStartDate,
    ScheduledEndDate,
    ActualStartDate,
    ActualEndDate,

    -- Distribute hours and cost across locations
    ActualResourceHrs / LocationCount AS ActualResourceHrs,
    PlannedCost       / LocationCount AS PlannedCost,
    ActualCost        / LocationCount AS ActualCost
FROM WorkOrderBOMAgg;
