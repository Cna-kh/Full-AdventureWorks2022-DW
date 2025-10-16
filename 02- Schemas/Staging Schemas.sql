/* ======================================================================
   Database Context
   ----------------
   AdventureWorkStaging

   Purpose
   -------
   Create logical schemas to organize business domains such as:
     - CON → Conformed
     - HRS → Human Resources
     - PRO → Production
     - PUR → Purchasing
     - SAL → Sales

   Notes
   -----
   - These schemas are useful for segregating data mart tables.
   - Run this only once per database (will fail if schemas already exist).
   ====================================================================== */

USE AdventureWorkStaging;
GO

-- Create logical schemas for data warehouse subject areas
CREATE SCHEMA CON;  -- Contact / Consumer
CREATE SCHEMA HRS;  -- Human Resources
CREATE SCHEMA PRO;  -- Production
CREATE SCHEMA PUR;  -- Purchasing
CREATE SCHEMA SAL;  -- Sales
GO
