/* ======================================================================
   Purpose
   -------
   Retrieve department information from the HumanResources schema.

   Includes:
     • Department identifier
     • Department name
     • Department group classification

   ====================================================================== */

SELECT
    DepartmentID,           -- Unique identifier for the department
    Name AS DepartmentName, -- Descriptive name of the department
    GroupName AS DepartmentGroupName  -- Functional group (e.g., Manufacturing, Sales)
FROM HumanResources.Department;
