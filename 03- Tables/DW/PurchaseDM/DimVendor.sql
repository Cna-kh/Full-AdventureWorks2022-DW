/* ======================================================================
   Purpose
   -------
   Retrieve vendor details, including:
     • Account number and name
     • Credit rating (translated into descriptive categories)
     • Preferred and active status flags
     • Associated state/province information
   ====================================================================== */

SELECT
    v.BusinessEntityID AS VendorID,  -- Unique vendor identifier
    v.AccountNumber,                 -- Vendor account number
    v.Name AS VendorName,            -- Vendor company name

    -- Translate numeric credit rating to descriptive text
    CASE v.CreditRating
        WHEN 1 THEN 'Superior'
        WHEN 2 THEN 'Excellent'
        WHEN 3 THEN 'Above Average'
        WHEN 4 THEN 'Average'
        WHEN 5 THEN 'Below Average'
    END AS CreditRating,

    -- Preferred vendor flag translation
    CASE v.PreferredVendorStatus
        WHEN 0 THEN 'NotPreferred'
        WHEN 1 THEN 'Preferred'
    END AS PreferredVendorStatus,

    -- Active/inactive status translation
    CASE v.ActiveFlag
        WHEN 1 THEN 'Active'
        WHEN 0 THEN 'NotActive'
    END AS ActiveFlag,

    addr.StateProvinceID             -- State or province of vendor address

FROM Purchasing.Vendor AS v
LEFT JOIN Person.BusinessEntity AS be
    ON v.BusinessEntityID = be.BusinessEntityID
LEFT JOIN Person.BusinessEntityAddress AS bea
    ON be.BusinessEntityID = bea.BusinessEntityID
LEFT JOIN Person.Address AS addr
    ON bea.AddressID = addr.AddressID;
