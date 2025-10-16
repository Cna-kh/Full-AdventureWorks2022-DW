/* ======================================================================
   Purpose
   -------
   Extract education levels from JobCandidate.Resume (XML, AdventureWorks)
   and return a distinct list with:
     - LevelDiffLang : original (source) value (blank -> 'Unknown')
     - EducationLevel: normalized English value

   Notes
   -----
   - LTRIM/RTRIM + NULLIF handle empty/whitespace-only strings.
   - Extend the CASE mapping as your dictionary grows.
   ====================================================================== */

WITH XMLNAMESPACES (DEFAULT 'http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume'),

-- 1) Raw extraction from XML
EducationExtract AS (
    SELECT
        edu.ref.value('(Edu.Level)[1]', N'nvarchar(max)') AS EducationLevel_raw
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes('/Resume/Education') AS edu(ref)
),

-- 2) Trim & blank handling
LevelTrimmed AS (
    SELECT
        NULLIF(LTRIM(RTRIM(EducationLevel_raw)), N'') AS EducationLevel_src
    FROM EducationExtract
),

-- 3) Normalization / translation
LevelNormalized AS (
    SELECT
        /* Original (for display) with 'Unknown' if missing */
        ISNULL(EducationLevel_src, N'Unknown') AS LevelDiffLang,

        /* Normalized English mapping; fallback to original if no match */
        CASE
            WHEN EducationLevel_src IS NULL          THEN N'Unknown'
            /* -------------------- French -------------------- */
            WHEN EducationLevel_src = N'Maîtrise'    THEN N'Master'
            /* -------------------- Thai ---------------------- */
            WHEN EducationLevel_src = N'ปริญญาตรี'   THEN N'Bachelor'
            WHEN EducationLevel_src = N'ปริญญาตร'    THEN N'Bachelor'   -- possible misspelling in source
            /* -------------------- Chinese ------------------- */
            WHEN EducationLevel_src = N'学士'          THEN N'Bachelor'
            /* -------------------- Fallback ------------------ */
            ELSE EducationLevel_src
        END AS EducationLevel
    FROM LevelTrimmed
)

-- 4) Final, distinct list
SELECT DISTINCT
    LevelDiffLang,
    EducationLevel
FROM LevelNormalized
ORDER BY EducationLevel, LevelDiffLang;
