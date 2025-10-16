/* ======================================================================
   Purpose
   -------
   Create the ETLDocs database with specified data/log files
   and configure database options for SQL Server.

   Notes
   -----
   - Paths assume default instance file locations; adjust if needed.
   - Settings mirror a classic OLTP-style config unless noted otherwise.
   ====================================================================== */

-- ===========================
-- Create database & files
-- ===========================
CREATE DATABASE [ETLDocs]
  CONTAINMENT = NONE
  ON  PRIMARY 
(
    NAME       = N'ETLDocs',
    FILENAME   = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\ETLDocs.mdf',
    SIZE       = 8192KB,
    FILEGROWTH = 65536KB
)
LOG ON 
(
    NAME       = N'ETLDocs_log',
    FILENAME   = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\ETLDocs_log.ldf',
    SIZE       = 8192KB,
    FILEGROWTH = 65536KB
)
WITH LEDGER = OFF;  -- Database ledger disabled
GO

-- ===========================
-- Compatibility level
-- ===========================
ALTER DATABASE [ETLDocs] SET COMPATIBILITY_LEVEL = 160; 
GO

-- ===========================
-- ANSI/behavioral settings
-- (classic defaults; ensure alignment with app expectations)
-- ===========================
ALTER DATABASE [ETLDocs] SET ANSI_NULL_DEFAULT OFF;
GO
ALTER DATABASE [ETLDocs] SET ANSI_NULLS OFF;
GO
ALTER DATABASE [ETLDocs] SET ANSI_PADDING OFF;
GO
ALTER DATABASE [ETLDocs] SET ANSI_WARNINGS OFF;
GO
ALTER DATABASE [ETLDocs] SET ARITHABORT OFF;
GO
ALTER DATABASE [ETLDocs] SET AUTO_CLOSE OFF;     -- Keep DB open (recommended for servers)
GO
ALTER DATABASE [ETLDocs] SET AUTO_SHRINK OFF;    -- Avoid auto-shrink to prevent fragmentation
GO
ALTER DATABASE [ETLDocs] SET AUTO_CREATE_STATISTICS ON (INCREMENTAL = OFF);
GO
ALTER DATABASE [ETLDocs] SET AUTO_UPDATE_STATISTICS ON;
GO
ALTER DATABASE [ETLDocs] SET CURSOR_CLOSE_ON_COMMIT OFF;
GO
ALTER DATABASE [ETLDocs] SET CURSOR_DEFAULT GLOBAL;
GO
ALTER DATABASE [ETLDocs] SET CONCAT_NULL_YIELDS_NULL OFF;
GO
ALTER DATABASE [ETLDocs] SET NUMERIC_ROUNDABORT OFF;
GO
ALTER DATABASE [ETLDocs] SET QUOTED_IDENTIFIER OFF;
GO
ALTER DATABASE [ETLDocs] SET RECURSIVE_TRIGGERS OFF;
GO
ALTER DATABASE [ETLDocs] SET DISABLE_BROKER;     -- Service Broker disabled
GO
ALTER DATABASE [ETLDocs] SET AUTO_UPDATE_STATISTICS_ASYNC OFF;
GO
ALTER DATABASE [ETLDocs] SET DATE_CORRELATION_OPTIMIZATION OFF;
GO
ALTER DATABASE [ETLDocs] SET PARAMETERIZATION SIMPLE;
GO
ALTER DATABASE [ETLDocs] SET READ_COMMITTED_SNAPSHOT OFF;  -- Snapshot isolation for RCSI is off
GO

-- ===========================
-- Access/recovery/page verify
-- ===========================
ALTER DATABASE [ETLDocs] SET READ_WRITE;
GO
ALTER DATABASE [ETLDocs] SET RECOVERY FULL;      -- Full recovery model
GO
ALTER DATABASE [ETLDocs] SET MULTI_USER;
GO
ALTER DATABASE [ETLDocs] SET PAGE_VERIFY CHECKSUM;  -- Strong corruption detection
GO
ALTER DATABASE [ETLDocs] SET TARGET_RECOVERY_TIME = 60 SECONDS;
GO
ALTER DATABASE [ETLDocs] SET DELAYED_DURABILITY = DISABLED;
GO

-- ===========================
-- Switch context & default FG
-- ===========================
USE [ETLDocs];
GO

-- Ensure PRIMARY is the default filegroup
IF NOT EXISTS (
    SELECT name FROM sys.filegroups
    WHERE is_default = 1 AND name = N'PRIMARY'
)
    ALTER DATABASE [ETLDocs] MODIFY FILEGROUP [PRIMARY] DEFAULT;
GO
