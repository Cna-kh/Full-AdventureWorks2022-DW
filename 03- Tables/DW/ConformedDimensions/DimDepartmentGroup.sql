/* ======================================================================
   Purpose
   -------
   Retrieve a distinct list of department group names 
   from the HumanResources.Department table.

   Includes:
     • Unique department group classifications (e.g., Manufacturing, Sales, Research & Development)
   ====================================================================== */

SELECT DISTINCT
    GroupName AS DepartmentGroupName   -- Unique department group name
FROM HumanResources.Department;
