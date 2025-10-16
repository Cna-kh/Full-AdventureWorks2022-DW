/* ======================================================================
   Purpose
   -------
   Parse Employment history from JobCandidate.Resume (XML) in AdventureWorks,
   returning one row per employment entry with normalized geo fields.

   Key points
   ----------
   - Converts ISO-like datetime strings in XML (drops trailing 'Z').
   - Normalizes selected Country/State/City names via CASE expressions.
   ====================================================================== */

-- Declare the default XML namespace used in AdventureWorks resumes
WITH XMLNAMESPACES (
    DEFAULT 'http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume'
),
EmploymentHistory AS (
    SELECT
        jc.JobCandidateID,

        /* -------- Date parsing from XML --------
           XML values look like '2008-03-01T00:00:00Z'.
           We strip 'Z' and TRY_CONVERT to avoid hard failures on bad data. */
        TRY_CONVERT(
            datetime,
            REPLACE(emp.ref.value('(Emp.StartDate)[1]', 'nvarchar(20)'), N'Z', N''),
            101
        ) AS StartDate,

        TRY_CONVERT(
            datetime,
            REPLACE(emp.ref.value('(Emp.EndDate)[1]',   'nvarchar(20)'), N'Z', N''),
            101
        ) AS EndDate,

        /* -------- Core employment fields -------- */
        emp.ref.value('(Emp.OrgName)[1]',            'nvarchar(100)') AS OrgName,
        emp.ref.value('(Emp.JobTitle)[1]',           'nvarchar(100)') AS JobTitle,
        emp.ref.value('(Emp.Responsibility)[1]',     'nvarchar(max)') AS Responsibility,
        emp.ref.value('(Emp.FunctionCategory)[1]',   'nvarchar(max)') AS FunctionCategory,
        emp.ref.value('(Emp.IndustryCategory)[1]',   'nvarchar(max)') AS IndustryCategory,

        /* -------- Geo fields --------
           Note: Path includes Location/Location/Loc.* as per AW schema. */
        emp.ref.value('(Emp.Location/Location/Loc.CountryRegion)[1]', 'nvarchar(max)') AS CountryRegion,
        emp.ref.value('(Emp.Location/Location/Loc.State)[1]',         'nvarchar(max)') AS [State],
        emp.ref.value('(Emp.Location/Location/Loc.City)[1]',          'nvarchar(max)') AS City
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes('/Resume/Employment') AS emp(ref)
)
SELECT
    JobCandidateID,
    OrgName,
    JobTitle,
    Responsibility,
    FunctionCategory,
    IndustryCategory,

    /* -------- Country normalization -------- */
    CASE
        WHEN CountryRegion = N'US'          THEN N'United States'
        WHEN CountryRegion = N'ประเทศไทย'    THEN N'Thailand'
        ELSE CountryRegion
    END AS CountryRegion,

    /* -------- State/Province normalization -------- */
    CASE
        WHEN [State] = N'กรุงเทพมหานคร'     THEN N'Bangkok'
        ELSE [State]
    END AS [State],

    /* -------- City normalization --------
       NOTE: Verify intended mappings. For example, Thai:
         - 'สีลม' commonly maps to 'Silom', not 'Windmill'.
       Adjust to your business glossary if needed. */
    CASE
        WHEN City = N'สาทร'     THEN N'Sathorn'
        WHEN City = N'พระโขนง'  THEN N'Phra Khanong'
        WHEN City = N'คลองเตย'   THEN N'Khlong Toei'
        WHEN City = N'ดุสิต'     THEN N'Dusit'
        WHEN City = N'ตลิ่งชัน'  THEN N'Taling Chan'
        WHEN City = N'สีลม'      THEN N'Windmill'  -- consider 'Silom' instead
        ELSE City
    END AS City,

    StartDate,
    EndDate
FROM EmploymentHistory;
