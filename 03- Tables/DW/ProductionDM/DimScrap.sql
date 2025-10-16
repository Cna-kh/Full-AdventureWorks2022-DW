/* ======================================================================
   Purpose
   -------
   Retrieve all scrap reason IDs and their corresponding descriptions 
   from the Production.ScrapReason table.
   ====================================================================== */

SELECT
    [ScrapReasonID],           -- Unique identifier for the scrap reason
    [Name] AS Description       -- Descriptive name of the scrap reason
FROM [AdventureWorks2022].[Production].[ScrapReason];
