USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_SalesPerson]    Script Date: 10/15/2025 1:39:55 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_SalesPerson](
	[BusinessEntityID] [int] NULL,
	[TerritoryID] [int] NULL,
	[SalesQuota] [money] NULL,
	[Bonus] [money] NULL,
	[CommissionPct] [money] NULL,
	[SalesYTD] [money] NULL,
	[SalesLastYear] [money] NULL
) ON [PRIMARY]
GO


