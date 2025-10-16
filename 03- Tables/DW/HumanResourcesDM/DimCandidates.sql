/* ======================================================================
   Purpose
   -------
   Extract detailed candidate resume data from JobCandidate.Resume (XML)
   including:
     - Personal information (Name fields)
     - Skills
     - Address (Country, State, City)
     - Contact info (Email, Website)
     - Hiring status
   ====================================================================== */

WITH CandidateResumes AS (
    SELECT
        jc.JobCandidateID,

        -- Mark whether candidate is hired (BusinessEntityID not NULL)
        CASE 
            WHEN jc.BusinessEntityID IS NULL THEN 0 
            ELSE 1 
        END AS IsHired,

        /* ------------------------- Name Fields ------------------------- */
        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (/Resume/Name/Name.Prefix)[1]',
            'nvarchar(30)'
        ) AS [Name.Prefix],

        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (/Resume/Name/Name.First)[1]',
            'nvarchar(30)'
        ) AS [Name.First],

        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (/Resume/Name/Name.Middle)[1]',
            'nvarchar(30)'
        ) AS [Name.Middle],

        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (/Resume/Name/Name.Last)[1]',
            'nvarchar(30)'
        ) AS [Name.Last],

        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (/Resume/Name/Name.Suffix)[1]',
            'nvarchar(30)'
        ) AS [Name.Suffix],

        /* ------------------------- Skills ------------------------- */
        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (/Resume/Skills)[1]',
            'nvarchar(max)'
        ) AS Skills,

        /* ------------------------- Address ------------------------- */
        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Address/Addr.Type)[1]',
            'nvarchar(30)'
        ) AS AddrType,

        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Address/Addr.Location/Location/Loc.CountryRegion)[1]',
            'nvarchar(100)'
        ) AS CountryRegion,

        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Address/Addr.Location/Location/Loc.State)[1]',
            'nvarchar(100)'
        ) AS [State],

        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Address/Addr.Location/Location/Loc.City)[1]',
            'nvarchar(100)'
        ) AS City,

        /* ------------------------- Contact Info ------------------------- */
        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (/Resume/EMail)[1]',
            'nvarchar(max)'
        ) AS EMail,

        r.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (/Resume/WebSite)[1]',
            'nvarchar(max)'
        ) AS WebSite

    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(
        N'declare default element namespace 
          "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
          /Resume'
    ) AS r(ref)
)

-- ========================== Final Output ==========================
SELECT
    JobCandidateID,
    IsHired,
    [Name.Prefix] AS Prefix,
    [Name.First]  AS FirstName,
    [Name.Middle] AS MiddleName,
    [Name.Last]   AS LastName,
    Skills,

    /* Normalize Address Type */
    CASE
        WHEN AddrType = N'家庭'  THEN 'Home'
        WHEN AddrType = N'บ้าน ' THEN 'Home'
        ELSE AddrType
    END AS AddressType,

    /* Normalize Country Region */
    CASE
        WHEN CountryRegion = N'ประเทศไทย' THEN 'Thailand'
        WHEN CountryRegion = N'US'         THEN 'United States'
        ELSE CountryRegion
    END AS CountryRegion,

    /* Normalize State (Thai -> English) */
    CASE
        WHEN [State] = N'กรุงเทพมหานคร' THEN 'Bangkok'
        ELSE [State]
    END AS [State],

    /* Normalize City (Thai -> English Transliteration) */
    CASE
        WHEN City = N'ราชเทว'  THEN 'Ratchathew'
        WHEN City = N'ดุสิต'    THEN 'Dusit'
        WHEN City = N'ตลิ่งชัน' THEN 'Taling Chan'
        ELSE City
    END AS City

FROM CandidateResumes;
