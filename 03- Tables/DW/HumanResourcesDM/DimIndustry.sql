/* ======================================================================
   Purpose
   -------
   Extract unique Industry categories from JobCandidate.Resume (XML)
   and provide:
     - IndustryDiffLang : original source value (blank -> 'Unknown')
     - Industry         : normalized English value (via CASE mapping)

   Notes
   -----
   - LTRIM/RTRIM + NULLIF handle empty/whitespace-only strings.
   - Use N'' for Unicode literals (French/Chinese/Thai).
   ====================================================================== */

WITH XMLNAMESPACES (DEFAULT 'http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume'),

-- 1) Raw extraction from XML
EmploymentIndustryExtract AS (
    SELECT
        emp.ref.value('(Emp.IndustryCategory)[1]', N'nvarchar(max)') AS Industry_raw
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes('/Resume/Employment') AS emp(ref)
),

-- 2) Trim & blank handling
IndustryTrimmed AS (
    SELECT
        NULLIF(LTRIM(RTRIM(Industry_raw)), N'') AS Industry_src
    FROM EmploymentIndustryExtract
),

-- 3) Normalization / translation
IndustryNormalized AS (
    SELECT
        /* Original (for display); show 'Unknown' if missing */
        ISNULL(Industry_src, N'Unknown') AS IndustryDiffLang,

        /* Normalized English mapping; fall back to original if no match */
        CASE
            /* -------------------- French -------------------- */
            WHEN Industry_src = N'Agro-alimentaire'           THEN N'Agri-food'

            /* -------------------- Chinese -------------------- */
            WHEN Industry_src = N'进出口'                        THEN N'Import/Export'
            WHEN Industry_src = N'食品和饮料'                     THEN N'Food and Beverage'
            WHEN Industry_src = N'制造'                         THEN N'Manufacturing'

            /* -------------------- Thai -------------------- */
            WHEN Industry_src = N'นำเข้า/ส่งออก'                 THEN N'Import/Export'
            WHEN Industry_src = N'อาหารและเครื่องดื่ม'            THEN N'Food and Beverage'
            WHEN Industry_src = N'อุตสาหกรรมการผลิต'              THEN N'Manufacturing'

            /* -------------- Fallbacks -------------- */
            WHEN Industry_src IS NULL                         THEN N'Unknown'
            ELSE Industry_src
        END AS Industry
    FROM IndustryTrimmed
)

-- 4) Final, distinct list
SELECT DISTINCT
    IndustryDiffLang,
    Industry
FROM IndustryNormalized
ORDER BY Industry, IndustryDiffLang;
