/* ======================================================================
   Purpose
   -------
   Extract individual customer information (non–reseller) from the 
   AdventureWorks database by flattening Person, Demographics (XML),
   Address, Phone, and Email details into a single record per customer.

   Highlights
   ----------
   • Excludes store-based (B2B) customers → StoreID IS NULL.
   • Parses XML demographics from the IndividualSurvey namespace.
   • Deduplicates multiple addresses/phones using ROW_NUMBER().
   • Outputs one row per unique CustomerID.

   ====================================================================== */

-- ===============================================================
-- 1. Extract raw individual customer details and demographics
-- ===============================================================
WITH cte_individual_customer_demographics AS (
    SELECT
        c.CustomerID,
        c.AccountNumber,

        -- --------------------------
        -- Person & Phone Information
        -- --------------------------
        pr.FirstName,
        pr.MiddleName,
        pr.LastName,
        ph.PhoneNumber,
        pnt.PhoneNumberTypeID,

        -- --------------------------
        -- Demographics (XML fields)
        -- --------------------------
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:TotalPurchaseYTD)[1]',
            'numeric(18,3)'
        ) AS TotalPurchaseYTD,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:DateFirstPurchase)[1]',
            'date'
        ) AS DateFirstPurchase,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:BirthDate)[1]',
            'date'
        ) AS BirthDate,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:MaritalStatus)[1]',
            'varchar(1)'
        ) AS MaritalStatus,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:YearlyIncome)[1]',
            'varchar(100)'
        ) AS YearlyIncome,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:Gender)[1]',
            'varchar(1)'
        ) AS Gender,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:TotalChildren)[1]',
            'int'
        ) AS TotalChildren,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:NumberChildrenAtHome)[1]',
            'int'
        ) AS NumberChildrenAtHome,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:Education)[1]',
            'varchar(50)'
        ) AS Education,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:Occupation)[1]',
            'varchar(50)'
        ) AS Occupation,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:HomeOwnerFlag)[1]',
            'bit'
        ) AS HomeOwnerFlag,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:NumberCarsOwned)[1]',
            'smallint'
        ) AS NumberCarsOwned,
        pr.Demographics.value(
            'declare namespace ns="http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/IndividualSurvey";
             (/ns:IndividualSurvey/ns:CommuteDistance)[1]',
            'varchar(20)'
        ) AS CommuteDistance,

        -- --------------------------
        -- Contact & Address Details
        -- --------------------------
        em.EmailAddress,
        ad.AddressLine1,
        ad.AddressLine2,
        ad.StateProvinceID,
        at.AddressTypeID

    FROM Sales.Customer AS c
    LEFT JOIN Person.Person AS pr
        ON pr.BusinessEntityID = c.PersonID
    LEFT JOIN Person.PersonPhone AS ph
        ON ph.BusinessEntityID = pr.BusinessEntityID
    LEFT JOIN Person.PhoneNumberType AS pnt
        ON pnt.PhoneNumberTypeID = ph.PhoneNumberTypeID
    LEFT JOIN Person.EmailAddress AS em
        ON em.BusinessEntityID = pr.BusinessEntityID
    LEFT JOIN Person.BusinessEntity AS be
        ON be.BusinessEntityID = pr.BusinessEntityID
    LEFT JOIN Person.BusinessEntityAddress AS bea
        ON bea.BusinessEntityID = be.BusinessEntityID
    LEFT JOIN Person.AddressType AS at
        ON at.AddressTypeID = bea.AddressTypeID
    LEFT JOIN Person.Address AS ad
        ON ad.AddressID = bea.AddressID
    LEFT JOIN Person.StateProvince AS sp
        ON sp.StateProvinceID = ad.StateProvinceID
    LEFT JOIN Person.CountryRegion AS cr
        ON cr.CountryRegionCode = sp.CountryRegionCode

    WHERE c.StoreID IS NULL  -- Include only individual (non-store) customers
),

-- ===============================================================
-- 2. Deduplicate multiple address/phone records per customer
-- ===============================================================
cte_customer_dedup AS (
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY CustomerID
            ORDER BY AddressTypeID, PhoneNumberTypeID
        ) AS rn,
        *
    FROM cte_individual_customer_demographics
)

-- ===============================================================
-- 3. Final Output: One record per unique customer
-- ===============================================================
SELECT *
FROM cte_customer_dedup
WHERE rn = 1;
