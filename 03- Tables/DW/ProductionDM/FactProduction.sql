/* ======================================================================
   Purpose
   -------
   Aggregate work order routing data with base work order details to compute:
     - Total actual resource hours
     - Total planned cost
     - Total actual cost
   grouped by each work order.

   ====================================================================== */

SELECT
    a.WorkOrderID,
    a.ProductID,
    a.ScrapReasonID,
    a.OrderQty,
    a.ScrappedQty,
    a.StartDate,
    a.EndDate,
    a.DueDate,

    -- Aggregated metrics from WorkOrderRouting
    SUM(b.ActualResourceHrs) AS TotalActualResourceHrs,
    SUM(b.PlannedCost)       AS TotalPlannedCost,
    SUM(b.ActualCost)        AS TotalActualCost

FROM Production.WorkOrder AS a
LEFT JOIN Production.WorkOrderRouting AS b
    ON a.WorkOrderID = b.WorkOrderID

GROUP BY
    a.WorkOrderID,
    a.ProductID,
    a.ScrapReasonID,
    a.OrderQty,
    a.ScrappedQty,
    a.StartDate,
    a.EndDate,
    a.DueDate;
