# 🏭 AdventureWorks Manufacturing Data Warehouse (Educational Project)

## 🧠 Purpose

The purpose of this project is to **demonstrate the end-to-end workflow** of designing a data warehouse—from data modeling and staging to transformation and loading—using a **realistic business scenario** in the manufacturing industry.  
It is intended as a **training and portfolio project** for those learning **Data Engineering**, **ETL development**, and **Data Warehouse Design** concepts.

---

## 🚀 Project Motivation

Microsoft provides a **reference data warehouse model** for the AdventureWorks business as part of its educational datasets.  
While that model offers an excellent foundation for learning the basics of dimensional modeling and ETL, this project takes it **a step further** by building a **more comprehensive and realistic data warehouse** for the same business domain.

**Key improvements include:**

- 🏭 **Expanded Business Domains:**  
  In the designed data warehouse, in addition to the **Sales**, **After-Sales Service**, and **Finance** domains that already existed in Microsoft’s original AdventureWorks Data Warehouse, the following additional business areas were developed and integrated: **Human Resources (HR)**, **Procurement**, and **Production**.  

- 💡 **Fully Documented Transformation Logic:**  
  The **queries used to generate all dimension and fact tables** are thoroughly documented and explained throughout the project, providing complete visibility into the data transformation process from source to target.

- ⚙️ **Fully Scripted ETL Pipeline:**  
  Custom SQL and SSIS scripts were developed to demonstrate the full data flow from OLTP → Staging → DW.  

This enhanced version provides **a richer and more practical learning experience** for anyone studying **Data Warehouse Design**, **ETL Automation**, or **Business Intelligence architecture**.

---

## 📘 Project Overview

This repository presents a **sample educational project** demonstrating the **design and implementation of a data warehouse** for a **manufacturing business domain**.  
The project uses the **AdventureWorks OLTP** database as the **source system**, illustrating how to transform transactional data into an analytical model suitable for decision support.

---

## ⚙️ Key Highlights

1. **Finance & After‑Sales Sourcing from Microsoft DW**  
   The AdventureWorks **OLTP** database does **not include the Finance** or **After‑Sales Service** processes.  
   Since these domains **exist in Microsoft’s official AdventureWorks Data Warehouse**, ETL packages **from OLTP** were **not developed** for them. Instead, the corresponding tables were **directly imported from Microsoft’s DW** into this project’s warehouse model.

2. **HR Domain Enhancement**  
   To enrich the **Human Resources (HR)** data mart, a **Payroll process** was **artificially designed and added**.  
   This addition aims to provide an introductory example of payroll data mart modeling, a fundamental component of HR analytics.  
   The new tables were structured as **fact and dimension tables**, and the fact data was **synthetically generated using AI tools** for demonstration purposes.  

   **Added tables:**
   - `DimFactor`  
   - `FactWorkingHours`  

3. **Conceptual Data Warehouse Model**  
   The **conceptual model** of the data warehouse is available in the file **`04-Conceptual Model`**.  
   It was designed using the **DbSchema platform**, which provides a visual and interactive environment for modeling data architectures.  
   You can download DbSchema from the following link:  
   🔗 [https://dbschema.com/download.html](https://dbschema.com/download.html)

---

## 🧩 Project Structure & Execution Steps

1. **Database Creation** → Run the script in `01-Databases`.  
2. **Schema Creation** → Run the script in `02-Schemas`.  
3. **Staging Tables Creation** → Run the script in `03-Tables`.  
4. **Data Warehouse & ETL Preparation** → Execute the provided queries in `03-Tables` to create DW structures and prepare data for ETL.  
5. **ETL Execution** → Run the corresponding ETL package to populate the final data warehouse.

---
