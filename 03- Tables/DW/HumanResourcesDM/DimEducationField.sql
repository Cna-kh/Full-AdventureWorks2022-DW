/* ======================================================================
   Purpose
   -------
   Extract education majors from JobCandidate.Resume (XML)
   and normalize multilingual majors (French, Thai, Chinese) 
   into consistent English names.
   ====================================================================== */

WITH EducationExtract AS (
    SELECT
        -- Extract "Major" field from Resume XML
        edu.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Edu.Major)[1]',
            'nvarchar(50)'
        ) AS EducationMajor
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(
        N'declare default element namespace 
          "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
          /Resume/Education'
    ) AS edu(ref)
),

MajorNormalized AS (
    SELECT
        -- Map multilingual majors to standardized English equivalents
        CASE
            WHEN EducationMajor = ''                      THEN N'Unknown'
            WHEN EducationMajor = N'Génie mécanique'      THEN N'Mechanical Engineering'
            WHEN EducationMajor = N'บริหารธุรกิจ '         THEN N'Business'
            WHEN EducationMajor = N'วิศวกรรมอุตสาหการ'     THEN N'Industrial Engineering'
            WHEN EducationMajor = N'机械工程'               THEN N'Mechanical Engineering'
            WHEN EducationMajor = N'贸易'                  THEN N'Business'
            WHEN EducationMajor = N'Force de vente'       THEN N'Business'
            WHEN EducationMajor = N'Ingénierie industrielle' THEN N'Industrial Engineering'
            WHEN EducationMajor = N'Iวิศวกรรมเครื่องกล'    THEN N'Mechanical Engineering'
            WHEN EducationMajor = N'Ingénierie mécanique'  THEN N'Mechanical Engineering'
            WHEN EducationMajor = N'工业工程'               THEN N'Industrial Engineering'
            ELSE EducationMajor
        END AS EducationMajor,

        -- Keep the original major name (for multilingual comparison)
        EducationMajor AS MajorDiffLang
    FROM EducationExtract
)

-- Return distinct mappings between source and normalized majors
SELECT DISTINCT
    MajorDiffLang,
    EducationMajor
FROM MajorNormalized;
