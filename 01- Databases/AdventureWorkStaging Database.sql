/* ======================================================================
   Purpose
   -------
   Create the AdventureWorkStaging database with specified data/log files
   and configure database options for SQL Server.

   Notes
   -----
   - Paths assume default instance file locations; adjust if needed.
   - Settings mirror a classic OLTP-style config unless noted otherwise.
   ====================================================================== */

-- ===========================
-- Create database & files
-- ===========================
CREATE DATABASE [AdventureWorkStaging]
  CONTAINMENT = NONE
  ON  PRIMARY 
(
    NAME       = N'AdventureWorkStaging',
    FILENAME   = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\AdventureWorkStaging.mdf',
    SIZE       = 8192KB,
    FILEGROWTH = 65536KB
)
LOG ON 
(
    NAME       = N'AdventureWorkStaging_log',
    FILENAME   = N'C:\Program Files\Microsoft SQL Server\MSSQL16.MSSQLSERVER\MSSQL\DATA\AdventureWorkStaging_log.ldf',
    SIZE       = 8192KB,
    FILEGROWTH = 65536KB
)
WITH LEDGER = OFF;  -- Database ledger disabled
GO

-- ===========================
-- Compatibility level
-- ===========================
ALTER DATABASE [AdventureWorkStaging] SET COMPATIBILITY_LEVEL = 160; 
GO

-- ===========================
-- ANSI/behavioral settings
-- (classic defaults; ensure alignment with app expectations)
-- ===========================
ALTER DATABASE [AdventureWorkStaging] SET ANSI_NULL_DEFAULT OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET ANSI_NULLS OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET ANSI_PADDING OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET ANSI_WARNINGS OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET ARITHABORT OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET AUTO_CLOSE OFF;     -- Keep DB open (recommended for servers)
GO
ALTER DATABASE [AdventureWorkStaging] SET AUTO_SHRINK OFF;    -- Avoid auto-shrink to prevent fragmentation
GO
ALTER DATABASE [AdventureWorkStaging] SET AUTO_CREATE_STATISTICS ON (INCREMENTAL = OFF);
GO
ALTER DATABASE [AdventureWorkStaging] SET AUTO_UPDATE_STATISTICS ON;
GO
ALTER DATABASE [AdventureWorkStaging] SET CURSOR_CLOSE_ON_COMMIT OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET CURSOR_DEFAULT GLOBAL;
GO
ALTER DATABASE [AdventureWorkStaging] SET CONCAT_NULL_YIELDS_NULL OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET NUMERIC_ROUNDABORT OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET QUOTED_IDENTIFIER OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET RECURSIVE_TRIGGERS OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET DISABLE_BROKER;     -- Service Broker disabled
GO
ALTER DATABASE [AdventureWorkStaging] SET AUTO_UPDATE_STATISTICS_ASYNC OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET DATE_CORRELATION_OPTIMIZATION OFF;
GO
ALTER DATABASE [AdventureWorkStaging] SET PARAMETERIZATION SIMPLE;
GO
ALTER DATABASE [AdventureWorkStaging] SET READ_COMMITTED_SNAPSHOT OFF;  -- Snapshot isolation for RCSI is off
GO

-- ===========================
-- Access/recovery/page verify
-- ===========================
ALTER DATABASE [AdventureWorkStaging] SET READ_WRITE;
GO
ALTER DATABASE [AdventureWorkStaging] SET RECOVERY FULL;      -- Full recovery model
GO
ALTER DATABASE [AdventureWorkStaging] SET MULTI_USER;
GO
ALTER DATABASE [AdventureWorkStaging] SET PAGE_VERIFY CHECKSUM;  -- Strong corruption detection
GO
ALTER DATABASE [AdventureWorkStaging] SET TARGET_RECOVERY_TIME = 60 SECONDS;
GO
ALTER DATABASE [AdventureWorkStaging] SET DELAYED_DURABILITY = DISABLED;
GO

-- ===========================
-- Switch context & default FG
-- ===========================
USE [AdventureWorkStaging];
GO

-- Ensure PRIMARY is the default filegroup
IF NOT EXISTS (
    SELECT name FROM sys.filegroups
    WHERE is_default = 1 AND name = N'PRIMARY'
)
    ALTER DATABASE [AdventureWorkStaging] MODIFY FILEGROUP [PRIMARY] DEFAULT;
GO
