USE [AdventureWorkStaging]
GO

/****** Object:  Table [PRO].[Staging_Location]    Script Date: 10/15/2025 12:55:19 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PRO].[Staging_Location](
	[LocationID] [smallint] NULL,
	[LocationName] [nvarchar](50) NULL,
	[CostRate] [money] NULL,
	[Availability] [numeric](8, 2) NULL
) ON [PRIMARY]
GO


