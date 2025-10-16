/* ======================================================================
   Purpose
   -------
   Retrieve the list of all currencies used in the AdventureWorks2022 
   database, including:
     • Currency code (e.g., USD, EUR)
     • Currency name
     • Last modified date
   ====================================================================== */

SELECT
    [CurrencyCode],   -- Three-letter ISO code identifying the currency
    [Name],           -- Descriptive name of the currency
    [ModifiedDate]    -- Date the record was last updated
FROM [AdventureWorks2022].[Sales].[Currency];
