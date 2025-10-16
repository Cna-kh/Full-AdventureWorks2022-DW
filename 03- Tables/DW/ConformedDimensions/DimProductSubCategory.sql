/* ======================================================================
   Purpose
   -------
   Retrieve product subcategory information from the Production schema.

   Includes:
     • ProductSubcategoryID — unique identifier for each product subcategory
     • ProductCategoryID   — foreign key linking to ProductCategory
     • ProductSubCategoryName — descriptive name of the subcategory

   Notes
   -----
   - ProductSubcategory is the middle layer in the product hierarchy:
       ProductCategory → ProductSubcategory → Product.
   ====================================================================== */

SELECT
    [ProductSubcategoryID],            -- Unique identifier for subcategory
    [ProductCategoryID],               -- Links to ProductCategory
    [Name] AS ProductSubCategoryName   -- Descriptive subcategory name
FROM [AdventureWorks2022].[Production].[ProductSubcategory];
