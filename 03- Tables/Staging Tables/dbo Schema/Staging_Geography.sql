USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_Geography]    Script Date: 10/15/2025 12:42:04 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_Geography](
	[StateProvinceID] [int] NULL,
	[TerritoryID] [int] NULL,
	[StateProvinceCode] [nvarchar](80) NULL,
	[CountryRegionCode] [nvarchar](3) NULL,
	[ProvinceName] [nvarchar](50) NULL,
	[CountryRegionName] [nvarchar](50) NULL,
	[CandidateProvinceID] [bigint] NULL,
	[City] [nvarchar](100) NULL
) ON [PRIMARY]
GO


