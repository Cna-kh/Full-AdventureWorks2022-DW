/* ======================================================================
   Purpose
   -------
   Retrieve all production locations with their associated 
   cost rates and availability from the AdventureWorks2022 database.
   ====================================================================== */

SELECT
    [LocationID],       -- Unique identifier for the production location
    [Name] AS LocationName,  -- Descriptive name of the location
    [CostRate],         -- Overhead cost rate associated with this location
    [Availability]      -- Production capacity or availability indicator
FROM [AdventureWorks2022].[Production].[Location];
