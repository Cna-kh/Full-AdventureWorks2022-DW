/* ======================================================================
   Purpose
   -------
   Retrieve sales quota history for each salesperson, along with their
   corresponding employee National ID number.

   Includes:
     • Salesperson business entity linkage
     • Quota date and assigned sales quota value
     • Employee identifier (NationalIDNumber)

   Notes
   -----
   - Joins SalesPersonQuotaHistory → SalesPerson → Employee.
   - Each record represents a time-stamped sales quota for a salesperson.
   ====================================================================== */

SELECT
    sqh.BusinessEntityID,   -- Salesperson’s business entity ID
    e.NationalIDNumber,     -- Employee identifier from HR system
    sqh.QuotaDate,          -- Date for which the sales quota applies
    sqh.SalesQuota          -- Assigned sales quota amount
FROM Sales.SalesPersonQuotaHistory AS sqh
LEFT JOIN Sales.SalesPerson AS sp
    ON sqh.BusinessEntityID = sp.BusinessEntityID
LEFT JOIN HumanResources.Employee AS e
    ON sp.BusinessEntityID = e.BusinessEntityID;
