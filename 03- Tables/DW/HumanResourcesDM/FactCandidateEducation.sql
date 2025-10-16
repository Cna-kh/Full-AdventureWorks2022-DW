/* ======================================================================
   Purpose
   -------
   Parse Education entries from JobCandidate.Resume (XML, AdventureWorks
   schema), normalize some geo fields and GPA text anomalies, and return
   one row per education entry.

   Notes
   -----
   - TRY_CONVERT avoids hard failures on malformed dates or GPAs.
   - LTRIM/RTRIM applied before CASE mappings (Thai strings often carry
     trailing spaces in sample data).
   ====================================================================== */

WITH XMLNAMESPACES (DEFAULT 'http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume'),

-- 1) Raw extraction from XML
CandidateEducation AS (
    SELECT
        jc.JobCandidateID,

        -- Core education attributes
        edu.ref.value('(Edu.Level)[1]',  N'nvarchar(max)')   AS [Level],
        edu.ref.value('(Edu.Degree)[1]', N'nvarchar(50)')    AS Degree,
        edu.ref.value('(Edu.Major)[1]',  N'nvarchar(50)')    AS Major,
        edu.ref.value('(Edu.GPA)[1]',    N'nvarchar(20)')    AS GPA_raw,
        edu.ref.value('(Edu.GPAScale)[1]', N'nvarchar(20)')  AS GPAScale_raw,
        edu.ref.value('(Edu.School)[1]', N'nvarchar(100)')   AS School,

        -- Dates look like 'YYYY-MM-DDThh:mm:ssZ' -> strip 'Z' then convert
        TRY_CONVERT(datetime,
            REPLACE(edu.ref.value('(Edu.StartDate)[1]', N'nvarchar(20)'), N'Z', N''), 101
        ) AS StartDate,
        TRY_CONVERT(datetime,
            REPLACE(edu.ref.value('(Edu.EndDate)[1]',   N'nvarchar(20)'), N'Z', N''), 101
        ) AS EndDate,

        -- Location fields
        edu.ref.value('(Edu.Location/Location/Loc.CountryRegion)[1]', N'nvarchar(100)') AS CountryRegion_raw,
        edu.ref.value('(Edu.Location/Location/Loc.State)[1]',         N'nvarchar(100)') AS State_raw,
        edu.ref.value('(Edu.Location/Location/Loc.City)[1]',          N'nvarchar(100)') AS City_raw
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes('/Resume/Education') AS edu(ref)
),

-- 2) Normalization (trim + mappings + numeric GPA)
EducationNormalized AS (
    SELECT
        JobCandidateID,
        [Level],
        Degree,
        Major,
        School,

        /* ---- Country normalization (trim, then map) ---- */
        CASE
            WHEN LTRIM(RTRIM(CountryRegion_raw)) = N'ประเทศไทย' THEN N'Thailand'
            WHEN LTRIM(RTRIM(CountryRegion_raw)) = N'ประเทศไท'  THEN N'Thailand'
            WHEN LTRIM(RTRIM(CountryRegion_raw)) = N'US'         THEN N'United States'
            ELSE NULLIF(LTRIM(RTRIM(CountryRegion_raw)), N'')
        END AS CountryRegion,

        /* ---- State normalization (trim, then map) ---- */
        CASE
            WHEN LTRIM(RTRIM(State_raw)) = N'กรุงเทพมหานคร' THEN N'Bangkok'
            WHEN LTRIM(RTRIM(State_raw)) = N'นครปฐม'         THEN N'Nakhon Pathom'
            WHEN LTRIM(RTRIM(State_raw)) = N'ปทุมธานี'       THEN N'Pathum Thani'
            ELSE NULLIF(LTRIM(RTRIM(State_raw)), N'')
        END AS [State],

        /* ---- City normalization (trim, then map) ---- */
        CASE
            WHEN LTRIM(RTRIM(City_raw)) = N'รามคำแหง' THEN N'Ramkhamhaeng'
            WHEN LTRIM(RTRIM(City_raw)) = N'สามพราน'  THEN N'Sam Phran'
            WHEN LTRIM(RTRIM(City_raw)) = N'รังสิต'    THEN N'Rangsit'
            ELSE NULLIF(LTRIM(RTRIM(City_raw)), N'')
        END AS City,

        /* ---- GPA normalization ----
           - Some rows contain text like 'Menti' (likely 'Merit'); map to 3.5.
           - Else try to parse as float after trimming; non-numeric -> NULL. */
        TRY_CONVERT(float,
            CASE
                WHEN LTRIM(RTRIM(GPA_raw)) = N'Menti' THEN N'3.5'
                ELSE NULLIF(LTRIM(RTRIM(GPA_raw)), N'')
            END
        ) AS GPA,

        /* Keep GPAScale if you need later normalization to a 4.0 scale */
        TRY_CONVERT(float, NULLIF(LTRIM(RTRIM(GPAScale_raw)), N'')) AS GPAScale,

        StartDate,
        EndDate
    FROM CandidateEducation
)

-- 3) Final projection
SELECT
    JobCandidateID,
    [Level],
    Degree,
    Major,
    School,
    CountryRegion,
    [State],
    City,
    GPA,
    GPAScale,
    StartDate,
    EndDate
FROM EducationNormalized;
