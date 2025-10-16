/* ======================================================================
   Purpose
   -------
   Retrieve territory information from the Sales schema.

   Includes:
     • TerritoryID — unique identifier for each sales territory
     • TerritoryName — human-readable name of the territory
     • GeographicArea — higher-level regional grouping

   Notes
   -----
   - SalesTerritory defines geographic regions used for sales reporting,
     quota assignment, and regional performance tracking.
   ====================================================================== */

SELECT
    TerritoryID,           -- Unique identifier for the sales territory
    [Name]  AS TerritoryName,    -- Descriptive name of the territory
    [Group] AS GeographicArea    -- Regional grouping (e.g., North America, Europe)
FROM Sales.SalesTerritory;
