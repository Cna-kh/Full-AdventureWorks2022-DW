/* ======================================================================
   Purpose
   -------
   Extract unique employment job titles from JobCandidate.Resume (XML)
   and provide:
     - JobDiffLang : original (source) title (blank -> 'Unknown')
     - JobTitle    : normalized English title per mapping

   Notes
   -----
   - LTRIM/RTRIM + NULLIF handle trailing/leading spaces and empty strings.
   - DISTINCT applied after normalization to de-duplicate outputs.
   ====================================================================== */

WITH XMLNAMESPACES (DEFAULT 'http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume'),

-- 1) Raw extraction from XML
EmploymentJobTitles AS (
    SELECT
        emp.ref.value('(Emp.JobTitle)[1]', N'nvarchar(100)') AS JobTitle_raw
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes('/Resume/Employment') AS emp(ref)
),

-- 2) Trim & blank handling
JobTitlesTrimmed AS (
    SELECT
        -- Turn '' (or whitespace-only) into NULL so CASE logic is simpler
        NULLIF(LTRIM(RTRIM(JobTitle_raw)), N'') AS JobTitle_src
    FROM EmploymentJobTitles
),

-- 3) Normalization / translation
NormalizedJobTitles AS (
    SELECT
        -- Original for display (unknown if missing)
        ISNULL(JobTitle_src, N'Unknown') AS JobDiffLang,

        -- Normalized English title (falls back to original if no mapping)
        CASE
            /* -------------------- French -------------------- */
            WHEN JobTitle_src = N'Directeur commercial'           THEN N'Sales Manager'
            WHEN JobTitle_src = N'Ingénieur commercial senior'     THEN N'Senior Sales Engineer'
            WHEN JobTitle_src = N'Ingénieur commercial'            THEN N'Sales Associate'
            WHEN JobTitle_src = N'Directeur de la production'      THEN N'Production Manager'
            WHEN JobTitle_src = N'Chef mécanicien'                 THEN N'Lead Machinist'
            WHEN JobTitle_src = N'Mécanicien'                      THEN N'Machinist'
            WHEN JobTitle_src = N'Aide-mécanicien'                 THEN N'Assistant Machinist'

            /* -------------------- Chinese -------------------- */
            WHEN JobTitle_src = N'销售经理'                           THEN N'Sales Manager'
            WHEN JobTitle_src = N'高级销售助理'                         THEN N'Senior Sales Engineer'
            WHEN JobTitle_src = N'销售助理'                             THEN N'Sales Associate'
            WHEN JobTitle_src = N'生产经理'                             THEN N'Production Manager'
            WHEN JobTitle_src = N'机械师主管'                           THEN N'Lead Machinist'
            WHEN JobTitle_src = N'机械师'                               THEN N'Machinist'
            WHEN JobTitle_src = N'助理机械师'                           THEN N'Assistant Machinist'

            /* -------------------- Thai -------------------- */
            WHEN JobTitle_src = N'ผู้จัดการฝ่ายขาย'                      THEN N'Sales Manager'
            WHEN JobTitle_src = N'พนักงานขายอาวุโส'                     THEN N'Senior Sales Engineer'
            WHEN JobTitle_src = N'พนักงานขาย'                           THEN N'Sales Associate'
            WHEN JobTitle_src = N'ผู้จัดการฝ่ายผลิต'                     THEN N'Production Manager'
            WHEN JobTitle_src = N'หัวหน้าช่างยนต์'                       THEN N'Lead Machinist'
            WHEN JobTitle_src = N'ช่างยนต์'                              THEN N'Machinist'
            WHEN JobTitle_src = N'ผู้ช่วยช่างยนต์'                        THEN N'Assistant Machinist'

            /* -------------- Fallbacks -------------- */
            WHEN JobTitle_src IS NULL                                THEN N'Unknown'
            ELSE JobTitle_src
        END AS JobTitle
    FROM JobTitlesTrimmed
)

-- 4) Final, distinct list
SELECT DISTINCT
    JobDiffLang,
    JobTitle
FROM NormalizedJobTitles
ORDER BY JobTitle, JobDiffLang;
