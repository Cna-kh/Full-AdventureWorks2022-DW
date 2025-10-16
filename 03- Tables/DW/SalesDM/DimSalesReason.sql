/* ======================================================================
   Purpose
   -------
   Retrieve all sales reasons and their corresponding categories from 
   the AdventureWorks2022 database.

   Includes:
     • Sales reason identifier
     • Name of the sales reason
     • Type/category of the reason
   ====================================================================== */

SELECT
    [SalesReasonID],   -- Unique identifier for the sales reason
    [Name],            -- Descriptive name of the sales reason
    [ReasonType]       -- Category or classification (e.g., Promotion, Marketing)
FROM [AdventureWorks2022].[Sales].[SalesReason];
