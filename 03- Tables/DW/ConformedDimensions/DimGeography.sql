/* ======================================================================
   Purpose
   -------
   Extract candidate location data from the XML Resume field (Employment,
   Education, and Address sections), standardize inconsistent geo names,
   generate a surrogate key for candidate provinces, and reconcile against
   the reference State/Province table.

   Notes
   -----
   - XQuery uses the AdventureWorks Resume default namespace.
   - UNIONs align types to NVARCHAR(100) for Country/State/City.
   - Standardization is done via CASE mappings (no trimming applied).
   - Final reconciliation uses FULL OUTER JOIN to surface unmatched rows.
   ====================================================================== */

-- ===========================================================
-- 1) Raw extraction from Resume XML (Employment / Education / Address)
-- ===========================================================
WITH cte_resume_locations AS (   -- Extract raw Country/State/City from XML across Employment, Education, and Address
    /* NOTE:
       - Each XQuery uses the default namespace for the AdventureWorks Resume schema.
       - .nodes(...) shreds to rowset; .value(...) pulls scalar values.
       - nvarchar(100) chosen consistently across UNION branches.
    */
    SELECT
        Emp.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Emp.Location/Location/Loc.CountryRegion)[1]', N'nvarchar(100)') AS CountryRegion,
        Emp.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Emp.Location/Location/Loc.State)[1]',          N'nvarchar(100)') AS [State],
        Emp.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Emp.Location/Location/Loc.City)[1]',           N'nvarchar(100)') AS City
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                                 /Resume/Employment') AS Emp(ref)

    UNION

    SELECT
        Edu.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Edu.Location/Location/Loc.CountryRegion)[1]',  N'nvarchar(100)') AS CountryRegion,
        Edu.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Edu.Location/Location/Loc.State)[1]',          N'nvarchar(100)') AS [State],
        Edu.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Edu.Location/Location/Loc.City)[1]',           N'nvarchar(100)') AS City
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                                 /Resume/Education') AS Edu(ref)

    UNION

    SELECT
        Res.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Address/Addr.Location/Location/Loc.CountryRegion)[1]', N'nvarchar(100)') AS CountryRegion,
        Res.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Address/Addr.Location/Location/Loc.State)[1]',          N'nvarchar(100)') AS [State],
        Res.ref.value(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                       (Address/Addr.Location/Location/Loc.City)[1]',           N'nvarchar(100)') AS City
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                                 /Resume') AS Res(ref)
),

-- ===========================================================
-- 2) Standardize Country/State/City spellings / aliases
-- ===========================================================
cte_location_standardized AS (   -- Normalize common typos/aliases in Country/State/City
    /* TIP:
       If you have trailing/leading spaces in source data, consider wrapping with LTRIM(RTRIM(...)).
       Example: LTRIM(RTRIM(CountryRegion))
    */
    SELECT
        CASE
            WHEN CountryRegion IN (N'ประเทศไท', N'ประเทศไทย ', N'ประเทศไทย') THEN N'Thailand'
            WHEN CountryRegion = N'US'                                           THEN N'United States'
            ELSE CountryRegion
        END AS CountryRegion,

        CASE
            WHEN [State] IN (N'กรุงเทพมหานคร ', N'กรุงเทพมหานคร') THEN N'Bangkok'
            WHEN [State] = N'ปทุมธานี  '                           THEN N'Pathum Thani'
            WHEN [State] = N'นครปฐม  '                             THEN N'Nakhon Pathom'
            ELSE [State]
        END AS [State],

        CASE
            WHEN City = N'รังสิต'     THEN N'Rangsit'
            WHEN City = N'คลองเตย '   THEN N'Khlong Toei'
            WHEN City = N'ดุสิต '     THEN N'Dusit'
            WHEN City = N'ตลิ่งชัน '  THEN N'Taling Chan'
            WHEN City = N'พระโขนง'    THEN N'Phra Khanong'
            WHEN City = N'ราชเทว'     THEN N'Ratchathew'   -- verify intended transliteration
            WHEN City = N'รามคำแหง'   THEN N'Ramkhamhaeng'
            WHEN City = N'สาทร  '      THEN N'Sathorn'
            WHEN City = N'สีลม '       THEN N'Windmill'     -- verify: 'Silom' might be intended
            WHEN City = N'สามพราน '    THEN N'Sam Phran'
            ELSE City
        END AS City
    FROM cte_resume_locations
),

-- ===========================================================
-- 3) Generate surrogate key for standardized candidate locations
-- ===========================================================
cte_candidate_locations AS (      -- Add a surrogate key for the standardized candidate locations
    SELECT
        ROW_NUMBER() OVER (ORDER BY CountryRegion, [State], City) AS CandidateProvinceID,
        CountryRegion,
        [State],
        City
    FROM cte_location_standardized
),

-- ===========================================================
-- 4) Reference geography: State/Province with Country
-- ===========================================================
cte_stateprovince_reference AS (  -- Reference: State/Province joined to CountryRegion
    SELECT
        s.StateProvinceID,
        s.TerritoryID,
        s.StateProvinceCode,
        s.CountryRegionCode,
        s.[Name] AS ProvinceName,
        c.[Name] AS CountryRegionName
    FROM Person.StateProvince AS s
    LEFT JOIN Person.CountryRegion AS c
        ON c.CountryRegionCode = s.CountryRegionCode
)

-- ===========================================================
-- 5) Reconciliation: match standardized candidate locations to reference table
-- ===========================================================
SELECT
    ref.StateProvinceID,
    cand.CandidateProvinceID,
    ref.TerritoryID,
    COALESCE(ref.CountryRegionName, cand.CountryRegion) AS CountryRegionName,
    COALESCE(CAST(ref.StateProvinceCode AS nvarchar(80)), cand.[State]) AS StateProvinceCode,
    ref.CountryRegionCode,
    ref.ProvinceName,
    cand.City
FROM cte_stateprovince_reference AS ref
FULL OUTER JOIN cte_candidate_locations AS cand
    ON ref.CountryRegionName = cand.CountryRegion
   AND ref.StateProvinceCode = cand.[State];
