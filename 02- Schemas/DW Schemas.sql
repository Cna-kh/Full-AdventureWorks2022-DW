/* ======================================================================
   Database Context
   ----------------
   AdventureWorksDW

   Purpose
   -------
   Create logical schemas to organize business domains such as:
     - AFS → After-Sales
     - CON → Conformed
     - FIN → Finance
     - HRS → Human Resources
     - PRO → Production
     - PUR → Purchasing
     - SAL → Sales

   Notes
   -----
   - These schemas are useful for segregating data mart tables.
   - Run this only once per database (will fail if schemas already exist).
   ====================================================================== */

USE AdventureWorksDW;
GO

-- Create logical schemas for data warehouse subject areas
CREATE SCHEMA AFS;  -- After-Sales
CREATE SCHEMA CON;  -- Contact / Consumer
CREATE SCHEMA FIN;  -- Finance
CREATE SCHEMA HRS;  -- Human Resources
CREATE SCHEMA PRO;  -- Production
CREATE SCHEMA PUR;  -- Purchasing
CREATE SCHEMA SAL;  -- Sales
GO
