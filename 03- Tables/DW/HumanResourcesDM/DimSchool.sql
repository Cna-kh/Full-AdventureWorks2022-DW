/* ======================================================================
   Purpose
   -------
   Extract unique School names from JobCandidate.Resume (XML) and provide:
     1) SchoolDiffLang  : original (but empty -> 'Unknown')
     2) SchoolName      : normalized/transliterated name (selected cases)

   Notes
   -----
   - LTRIM/RTRIM handles trailing spaces found in sample data.
   - DISTINCT applied after normalization.
   ====================================================================== */

WITH XMLNAMESPACES (DEFAULT 'http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume'),

EducationSchools AS (
    SELECT
        -- Raw school value from XML
        edu.ref.value('(Edu.School)[1]', N'nvarchar(100)') AS School_raw
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes('/Resume/Education') AS edu(ref)
),
SchoolTrimmed AS (
    SELECT
        -- Trim whitespace; turn '' into NULL for easier CASE logic
        NULLIF(LTRIM(RTRIM(School_raw)), N'') AS School
    FROM EducationSchools
)
SELECT DISTINCT
    /* ----------------------------------------------------------
       1) SchoolDiffLang: preserve original text where possible;
          show 'Unknown' when source was empty/blank.
       ---------------------------------------------------------- */
    ISNULL(School, N'Unknown') AS SchoolDiffLang,

    /* ----------------------------------------------------------
       2) SchoolName: normalized / translated variants
          (extend this CASE or move to a mapping table as needed)
       ---------------------------------------------------------- */
    CASE
        WHEN School IS NULL                                 THEN N'Unknown'
        WHEN School = N'มหาวิทยาลัยสากล'                    THEN N'international university'
        WHEN School = N'มหาวิทยาลัยมหิดล'                   THEN N'Mahidol University'
        WHEN School = N'Lycée technique Émile Zola'          THEN N'Émile Zola Technical High School'
        WHEN School = N'Université d''Aix-Marseille'         THEN N'Aix-Marseille University'
        WHEN School = N'มหาวิทยาลัยรามคำแหง'                 THEN N'Ramkhamhaeng University'
        WHEN School = N'Université de Perpignan'             THEN N'University of Perpignan'
        WHEN School = N'Université de Lyon'                  THEN N'University of Lyon'
        ELSE School
    END AS SchoolName
FROM SchoolTrimmed;
