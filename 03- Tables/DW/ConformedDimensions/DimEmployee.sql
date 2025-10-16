/* ======================================================================
   Purpose
   -------
   Build a unified employee dataset combining HR, contact, and 
   organizational data, including:
     • Demographics (name, birth date, gender, marital status)
     • Department assignment (via EmployeeDepartmentHistory)
     • Contact information (email, phone, address)
     • Employment details (job title, hire date, pay type, status)
     • Location (state, country)
   
   Highlights
   ----------
   - Uses multiple joins across HR and Person schemas.
   - Deduplicates employees with multiple addresses/phones using ROW_NUMBER().
   - Returns one record per employee per StartDate period.

   ====================================================================== */

-- ===============================================================
-- 1. Extract core employee, department, and contact information
-- ===============================================================
WITH cte_employee_contact_address AS (
    SELECT
        -- =============================
        -- Keys and Geography
        -- =============================
        e.NationalIDNumber,
        sp.StateProvinceID,

        -- =============================
        -- Person Information
        -- =============================
        pr.FirstName,
        pr.MiddleName,
        pr.LastName,
        pr.Suffix,

        -- =============================
        -- Employment and Organization
        -- =============================
        e.BirthDate,
        e.OrganizationLevel,
        d.DepartmentID,
        e.JobTitle,
        e.MaritalStatus,
        e.Gender,
        e.HireDate,

        -- Bargaining flag based on pay type
        CASE
            WHEN e.SalariedFlag = 0 THEN 'Cannot Bargain'
            WHEN e.SalariedFlag = 1 THEN 'Can Bargain'
        END AS BargainingFlag,

        -- =============================
        -- Leave and Employment Status
        -- =============================
        e.VacationHours,
        e.SickLeaveHours,
        CASE
            WHEN e.CurrentFlag = 0 THEN 'NotActive'
            WHEN e.CurrentFlag = 1 THEN 'Active'
        END AS CurrentStatus,

        -- =============================
        -- Contact Information
        -- =============================
        em.EmailAddress,
        ph.PhoneNumber,

        -- =============================
        -- Address Information
        -- =============================
        ad.AddressLine1,
        ad.AddressLine2,

        -- =============================
        -- Type and Timeline Metadata
        -- =============================
        at.AddressTypeID,
        pnt.PhoneNumberTypeID,
        edh.StartDate,
        edh.EndDate

    FROM HumanResources.Employee AS e
    LEFT JOIN HumanResources.EmployeeDepartmentHistory AS edh
        ON edh.BusinessEntityID = e.BusinessEntityID
    LEFT JOIN HumanResources.Department AS d
        ON d.DepartmentID = edh.DepartmentID
    LEFT JOIN Person.Person AS pr
        ON pr.BusinessEntityID = e.BusinessEntityID
    LEFT JOIN Person.EmailAddress AS em
        ON em.BusinessEntityID = pr.BusinessEntityID
    LEFT JOIN Person.PersonPhone AS ph
        ON ph.BusinessEntityID = pr.BusinessEntityID
    LEFT JOIN Person.PhoneNumberType AS pnt
        ON pnt.PhoneNumberTypeID = ph.PhoneNumberTypeID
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
),

-- ===============================================================
-- 2. Deduplicate employees with multiple contact records
-- ===============================================================
cte_employee_contact_address_dedup AS (
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY NationalIDNumber, StartDate
            ORDER BY PhoneNumberTypeID, AddressTypeID
        ) AS rn,
        *
    FROM cte_employee_contact_address
)

-- ===============================================================
-- 3. Final Output: One record per employee per StartDate
-- ===============================================================
SELECT *
FROM cte_employee_contact_address_dedup
WHERE rn = 1;
