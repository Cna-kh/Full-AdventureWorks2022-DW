/* ======================================================================
   Purpose
   -------
   Extract company/organization names from JobCandidate.Resume (XML)
   and translate multilingual company names (Thai, French) 
   into English equivalents.
   ====================================================================== */

WITH EmploymentOrganizations AS (
    SELECT
        -- Extract the "OrgName" (company name) field from Resume XML
        emp.ref.value(
            N'declare default element namespace 
              "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
              (Emp.OrgName)[1]',
            'nvarchar(100)'
        ) AS CompanyName
    FROM HumanResources.JobCandidate AS jc
    CROSS APPLY jc.Resume.nodes(
        N'declare default element namespace 
          "http://schemas.microsoft.com/sqlserver/2004/07/adventure-works/Resume";
          /Resume/Employment'
    ) AS emp(ref)
)

-- Select unique company names with English translations
SELECT DISTINCT 
    CompanyName AS CompanyNameDiffLan, 

    CASE
        WHEN CompanyName = N'บริษัท เมจิค ทอยส์ '               THEN N'Magic Toys Company'
        WHEN CompanyName = N'Lumières citadines'                 THEN N'City Lights'
        WHEN CompanyName = N'Importations Internationales'       THEN N'International Imports'
        WHEN CompanyName = N'Café Plus'                          THEN N'Coffee Plus'
        WHEN CompanyName = N'เวิลด์วายด์อิมปอร์ต จำกัด '         THEN N'Worldwide Import Co.'
        WHEN CompanyName = N'บริษัทแสงไฟอุตสาหกรรม จำกัด '      THEN N'Industrial Lighting Company'
        WHEN CompanyName = N'สุขุมวิทไวเนอร'                      THEN N'Sukhumvit Winery'
        WHEN CompanyName = N'Jouets en folie'                    THEN N'Crazy Toys'
        WHEN CompanyName = N'Producteurs Associés'               THEN N'Associated Producers'
        WHEN CompanyName = N'กาแฟอาโรมา'                         THEN N'Aroma Coffee'
        WHEN CompanyName = N'สายการบินฟ้าคราม '                   THEN N'Blue Sky Airlines'
        WHEN CompanyName = N'Aéroports sans frontières'          THEN N'Airports Without Borders'
        ELSE CompanyName
    END AS CompanyName
FROM EmploymentOrganizations;
