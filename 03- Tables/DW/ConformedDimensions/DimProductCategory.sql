/* ======================================================================
   Purpose
   -------
   Retrieve product category information from the Production schema.

   Includes:
     • ProductCategoryID — unique identifier for each product category
     • ProductCategoryName — descriptive name of the category

   Notes
   -----
   - Serves as the top-level classification in the product hierarchy.
   ====================================================================== */

SELECT
    [ProductCategoryID],         -- Unique category identifier
    [Name] AS ProductCategoryName  -- Descriptive category name
FROM [AdventureWorks2022].[Production].[ProductCategory];
