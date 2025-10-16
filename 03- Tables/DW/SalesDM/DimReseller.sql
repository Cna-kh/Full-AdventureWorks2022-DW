/* ======================================================================
   Purpose
   -------
   Combine reseller store, address, and contact information 
   from AdventureWorks2022 to create a unified view of 
   store-level customer profiles, including:
     • Store demographics (from XML)
     • Address and region data
     • Contact name and phone (if available)
     • Business type normalization

   Notes
   -----
   - Store-backed customers have StoreID ≠ NULL and PersonID = NULL.
   - Store survey XML fields extracted from Sales.Store.Demographics.
   - Address/Phone de-duplicated by lowest AddressTypeID or PhoneTypeID.
   ====================================================================== */


-- ===========================================================
-- 1. Extract Store and Address Data (includes XML demographics)
-- ===========================================================
WITH cte_reseller_store_address AS (      -- CTE: store + XML attrs + address (may be multiple per store)
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY c.CustomerID
            ORDER BY at.AddressTypeID
        ) AS rn,                          -- Used to deduplicate addresses later

        c.CustomerID,
        s.SalesPersonID,
        c.AccountNumber,
        s.[Name] AS ResellerName,

        /* ---------------------------
           Extract StoreSurvey XML Data
           --------------------------- */
        s.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey";
             (/ns:StoreSurvey/ns:AnnualSales)[1]', 'int'
        ) AS AnnualSales,
        s.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey";
             (/ns:StoreSurvey/ns:AnnualRevenue)[1]', 'int'
        ) AS AnnualRevenue,
        s.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey";
             (/ns:StoreSurvey/ns:BankName)[1]', 'varchar(100)'
        ) AS BankName,
        s.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey";
             (/ns:StoreSurvey/ns:BusinessType)[1]', 'varchar(100)'
        ) AS BusinessType,
        s.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey";
             (/ns:StoreSurvey/ns:YearOpened)[1]', 'int'
        ) AS YearOpened,
        s.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey";
             (/ns:StoreSurvey/ns:Specialty)[1]', 'varchar(100)'
        ) AS ProductLine,
        s.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey";
             (/ns:StoreSurvey/ns:Brands)[1]', 'varchar(100)'
        ) AS Brands,
        s.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/StoreSurvey";
             (/ns:StoreSurvey/ns:NumberEmployees)[1]', 'int'
        ) AS NumberEmployees,

        /* ---------------------------
           Address Information
           --------------------------- */
        ad.AddressLine1,
        ad.AddressLine2,
        at.AddressTypeID,
        sp.StateProvinceID,

        /* ---------------------------
           Keys for later joins
           --------------------------- */
        c.StoreID,
        c.PersonID

    FROM Sales.Customer AS c
    LEFT JOIN Person.Person AS pr
        ON pr.BusinessEntityID = c.PersonID
    LEFT JOIN Person.PersonPhone AS ph
        ON ph.BusinessEntityID = pr.BusinessEntityID
    LEFT JOIN Person.PhoneNumberType AS pnt
        ON pnt.PhoneNumberTypeID = ph.PhoneNumberTypeID
    LEFT JOIN Sales.Store AS s
        ON s.BusinessEntityID = c.StoreID
    LEFT JOIN Person.BusinessEntity AS be
        ON be.BusinessEntityID = s.BusinessEntityID
    LEFT JOIN Person.BusinessEntityAddress AS bea
        ON bea.BusinessEntityID = be.BusinessEntityID
    LEFT JOIN Person.Address AS ad
        ON ad.AddressID = bea.AddressID
    LEFT JOIN Person.StateProvince AS sp
        ON sp.StateProvinceID = ad.StateProvinceID
    LEFT JOIN Person.AddressType AS at
        ON at.AddressTypeID = bea.AddressTypeID
    WHERE c.StoreID IS NOT NULL
      AND c.PersonID IS NULL      -- Reseller customers are store-backed only
),

-- ===========================================================
-- 2. Deduplicate Address Rows (keep lowest AddressTypeID)
-- ===========================================================
cte_reseller_store_address_dedup AS (
    SELECT *
    FROM cte_reseller_store_address
    WHERE rn = 1
),

-- ===========================================================
-- 3. Extract Contact Person Info (if store contact exists)
-- ===========================================================
cte_store_contact_raw AS (                -- Contact person for store + phone (may be multiple)
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY c.CustomerID
            ORDER BY pnt.PhoneNumberTypeID
        ) AS rn,                          -- Used to deduplicate phones later

        c.CustomerID,
        s.SalesPersonID,
        c.AccountNumber,

        -- Contact name & phone
        pr.FirstName,
        pr.MiddleName,
        pr.LastName,
        ph.PhoneNumber,
        pnt.PhoneNumberTypeID,

        -- Keys
        c.StoreID,
        c.PersonID

    FROM Sales.Customer AS c
    LEFT JOIN Person.Person AS pr
        ON pr.BusinessEntityID = c.PersonID
    LEFT JOIN Person.PersonPhone AS ph
        ON ph.BusinessEntityID = pr.BusinessEntityID
    LEFT JOIN Person.PhoneNumberType AS pnt
        ON pnt.PhoneNumberTypeID = ph.PhoneNumberTypeID
    LEFT JOIN Sales.Store AS s
        ON s.BusinessEntityID = c.StoreID
    LEFT JOIN Person.BusinessEntity AS be
        ON be.BusinessEntityID = s.BusinessEntityID
    LEFT JOIN Person.BusinessEntityAddress AS bea
        ON bea.BusinessEntityID = be.BusinessEntityID
    LEFT JOIN Person.Address AS ad
        ON ad.AddressID = bea.AddressID
    LEFT JOIN Person.StateProvince AS sp
        ON sp.StateProvinceID = ad.StateProvinceID
    LEFT JOIN Person.AddressType AS at
        ON at.AddressTypeID = bea.AddressTypeID
    WHERE c.StoreID IS NOT NULL
      AND c.PersonID IS NOT NULL   -- Typically yields 0 rows in AdventureWorks
),

-- ===========================================================
-- 4. Deduplicate Contact Rows (keep lowest PhoneNumberTypeID)
-- ===========================================================
cte_store_contact_dedup AS (
    SELECT *
    FROM cte_store_contact_raw
    WHERE rn = 1
)

-- ===========================================================
-- 5. Final Output: Combine Store, Address, and Contact
-- ===========================================================
SELECT
    ISNULL(sc.CustomerID, ra.CustomerID)       AS CustomerID,
    ISNULL(sc.SalesPersonID, ra.SalesPersonID) AS SalesPersonID,
    ISNULL(sc.AccountNumber, ra.AccountNumber) AS AccountNumber,

    sc.FirstName,
    sc.MiddleName,
    sc.LastName,
    ra.ResellerName,
    ra.AnnualSales,
    ra.AnnualRevenue,
    ra.BankName,

    -- Normalize business type
    CASE
        WHEN ra.BusinessType = 'OS' THEN 'Warehouse'
        WHEN ra.BusinessType = 'BS' THEN 'Specialty Bike Shop'
        WHEN ra.BusinessType = 'BM' THEN 'Value Added Reseller'
        ELSE ra.BusinessType
    END AS BusinessType,

    ra.YearOpened,
    ra.ProductLine,
    ra.Brands,
    ra.NumberEmployees,
    ra.AddressLine1,
    ra.AddressLine2,
    sc.PhoneNumber,
    ra.StateProvinceID
FROM cte_reseller_store_address_dedup AS ra
LEFT JOIN cte_store_contact_dedup AS sc
    ON sc.StoreID = ra.StoreID;
