USE [AdventureWorkStaging]
GO

/****** Object:  Table [Con].[Staging_Territory]    Script Date: 10/15/2025 12:39:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [Con].[Staging_Territory](
	[TerritoryID] [int] NULL,
	[TerritoryName] [nvarchar](50) NULL,
	[GeographicArea] [nvarchar](50) NULL
) ON [PRIMARY]
GO


