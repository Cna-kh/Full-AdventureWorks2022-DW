/* ======================================================================
   Purpose
   -------
   Extract education degrees from JobCandidate.Resume (XML)
   and normalize multilingual degree titles (French, Thai, Chinese)
   into consistent English equivalents.
   ====================================================================== */

WITH EducationExtract AS (
    SELECT
        -- Extract "Degree" field from Resume XML
        edu.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Edu.Degree)[1]',
            'nvarchar(50)'
        ) AS EducationDegree
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(
        N'declare default element namespace 
          "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
          /Resume/Education'
    ) AS edu(ref)
),

DegreeNormalized AS (
    SELECT
        -- Map multilingual degree names to normalized English equivalents
        CASE
            WHEN EducationDegree = N'Baccalauréat sciences et technologies industrielle'
                THEN N'Bachelor of industrial science and technology'
            WHEN EducationDegree = N'DUT Génie mécanique et Productique'
                THEN N'DUT Mechanical Engineering and Production'
            WHEN EducationDegree = N'Maîtrise de sciences et techniques'
                THEN N'Master of Science and Technology'
            WHEN EducationDegree = N'บธบ'
                THEN N'Bachelor of Business Administration'
            WHEN EducationDegree = N'Baccalauréat professionnel vente représentation'
                THEN N'Professional Bachelor in sales representation'
            WHEN EducationDegree = N'理学士'
                THEN N'Bachelor of Science'
            WHEN EducationDegree = N'高中'
                THEN N'Diploma'
            WHEN EducationDegree = N'วิทยาศาสตรบัณฑิต '
                THEN N'Bachelor of Science'
            ELSE EducationDegree
        END AS EducationDegree,

        -- Keep the original (source) degree name for reference
        EducationDegree AS EduDiffLang
    FROM EducationExtract
)

-- Return distinct degree name mappings (source vs. normalized)
SELECT DISTINCT
    EduDiffLang,
    EducationDegree
FROM DegreeNormalized;
