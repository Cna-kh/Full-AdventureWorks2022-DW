# ⚙️ ETL Execution Instructions

This document outlines the step-by-step procedure for executing the ETL process of the **AdventureWorks Data Warehouse** project.

---

## 🪜 Steps to Execute the ETL Package

1. **Create Databases, Schemas and Staging Tables**  
   Run the SQL scripts provided in the following folders to create the required databases and staging structures:  
   - `01- Databases` 
   - `02- Schemas` 
   - `03- Tables`  

2. **Open the SSIS Project (.ispac File)**  
   Launch **SQL Server Data Tools (SSDT)** or **Visual Studio**, then open the ETL project file:  
   - `AdventureWorksDW.ispac`  

3. **Review and Update Connection Managers (if needed)**  
   If your SQL Server instance name, credentials, or database paths differ from the defaults, open the **Connection Managers** tab and update them accordingly.

4. **Execute the ETL Package**  
   Run the main package:  
   - `41-ETL.dtsx`  
   This will perform the initial data extraction and load all dimension and fact tables into the data warehouse.

5. **Post-Execution Configuration**  
   After the **first full execution**, disable all **Data Flow Tasks** whose names start with:  
   - `FullLoad_OP_to_DW`  
   These tasks are intended only for the **initial full load**.  
   Since **Change Data Capture (CDC)** is applied on all fact tables, subsequent runs should use incremental loading.

---

## ✅ Notes

- Make sure that **SQL Server Agent** and **CDC jobs** are properly enabled before scheduling incremental ETL runs.  
- All packages were designed to be compatible with **SQL Server 2019 and later**.  
- For debugging or testing, you can execute the packages individually using **DTExec** or directly within **Visual Studio**.

---
