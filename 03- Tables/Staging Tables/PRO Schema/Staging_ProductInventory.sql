USE [AdventureWorkStaging]
GO

/****** Object:  Table [PRO].[Staging_ProductInventory]    Script Date: 10/15/2025 12:55:46 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PRO].[Staging_ProductInventory](
	[ProductID] [int] NULL,
	[LocationID] [smallint] NULL,
	[Shelf] [nvarchar](10) NULL,
	[Bin] [tinyint] NULL,
	[Quantity] [smallint] NULL
) ON [PRIMARY]
GO


