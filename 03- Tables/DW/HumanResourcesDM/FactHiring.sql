/* ======================================================================
   Purpose
   -------
   Extract the latest Education and Employment details from JobCandidate
   XML resumes (AdventureWorks schema) and return one row per candidate.

   Highlights
   ----------
   - Parses ISO-like dates in resume XML (drops trailing 'Z').
   - For employment rows with NULL EndDate (current job), uses StartDate
     as a fallback for ordering; see "Notes" for alternatives.
   ====================================================================== */

--==========================
-- Education (latest only)
--==========================
WITH EducationExtract AS (
    SELECT
        jc.JobCandidateID,
        jc.BusinessEntityID,
        /* Pull fields from Resume XML under /Resume/Education */
        edu.ref.value(
            N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Edu.Level)[1]',
            N'nvarchar(max)'
        ) AS [Level],

        /* Dates arrive like '2003-09-01T00:00:00Z' -> remove 'Z' then CONVERT */
        CONVERT(
            datetime,
            REPLACE(
                edu.ref.value(
                    N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                      (Edu.StartDate)[1]',
                    N'nvarchar(20)'
                ),
                N'Z', N''
            ),
            101
        ) AS StartDate,
        CONVERT(
            datetime,
            REPLACE(
                edu.ref.value(
                    N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                      (Edu.EndDate)[1]',
                    N'nvarchar(20)'
                ),
                N'Z', N''
            ),
            101
        ) AS EndDate,

        edu.ref.value(
            N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Edu.Degree)[1]',
            N'nvarchar(50)'
        ) AS Degree,
        edu.ref.value(
            N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Edu.Major)[1]',
            N'nvarchar(50)'
        ) AS Major,
        edu.ref.value(
            N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Edu.School)[1]',
            N'nvarchar(100)'
        ) AS School
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(
        N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
          /Resume/Education'
    ) AS edu(ref)
),
LatestEducation AS (
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY JobCandidateID
            ORDER BY EndDate DESC  -- latest education by completion date
        ) AS rn,
        *
    FROM EducationExtract
),
CandidateLatestEducation AS (
    SELECT
        JobCandidateID,
        BusinessEntityID,
        [Level],
        Degree,
        Major,
        School
    FROM LatestEducation
    WHERE rn = 1
),

--==========================
-- Employment (latest only)
--==========================
EmploymentExtract AS (
    SELECT
        jc.JobCandidateID,
        jc.BusinessEntityID,

        CONVERT(
            datetime,
            REPLACE(
                emp.ref.value(
                    N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                      (Emp.StartDate)[1]',
                    N'nvarchar(20)'
                ),
                N'Z', N''
            ),
            101
        ) AS StartDate,
        CONVERT(
            datetime,
            REPLACE(
                emp.ref.value(
                    N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
                      (Emp.EndDate)[1]',
                    N'nvarchar(20)'
                ),
                N'Z', N''
            ),
            101
        ) AS EndDate,

        emp.ref.value(
            N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Emp.JobTitle)[1]',
            N'nvarchar(100)'
        ) AS JobTitle,
        emp.ref.value(
            N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Emp.FunctionCategory)[1]',
            N'nvarchar(max)'
        ) AS FunctionCategory,
        emp.ref.value(
            N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Emp.IndustryCategory)[1]',
            N'nvarchar(max)'
        ) AS IndustryCategory
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(
        N'declare default element namespace "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
          /Resume/Employment'
    ) AS emp(ref)
),
EmploymentWithEnd AS (
    SELECT
        JobCandidateID,
        BusinessEntityID,
        StartDate,
        /* If EndDate is NULL (current job), fallback to StartDate for ordering.
           See "Notes" for a different approach if you want "current job" to win. */
        COALESCE(EndDate, StartDate) AS EndDate,
        JobTitle,
        FunctionCategory,
        IndustryCategory
    FROM EmploymentExtract
),
LatestEmployment AS (
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY JobCandidateID
            ORDER BY EndDate DESC  -- most recent job by (possibly coalesced) end date
        ) AS rn,
        *
    FROM EmploymentWithEnd
),
CandidateLatestEmployment AS (
    SELECT
        JobCandidateID,
        BusinessEntityID,
        JobTitle,
        FunctionCategory,
        IndustryCategory
    FROM LatestEmployment
    WHERE rn = 1
)

--==========================
-- Final projection
--==========================
SELECT
    edu.JobCandidateID,
    /* Hired flag: did this candidate become an employee (BusinessEntityID present)? */
    CASE WHEN edu.BusinessEntityID IS NULL THEN 0 ELSE 1 END AS IsHired,

    -- Latest education attributes
    edu.Degree,
    edu.[Level],
    edu.Major,
    edu.School,

    -- Latest employment attributes (NULL if no employment in resume)
    emp.FunctionCategory,
    emp.IndustryCategory,
    emp.JobTitle
FROM CandidateLatestEducation AS edu
LEFT JOIN CandidateLatestEmployment AS emp
    ON emp.JobCandidateID = edu.JobCandidateID;
