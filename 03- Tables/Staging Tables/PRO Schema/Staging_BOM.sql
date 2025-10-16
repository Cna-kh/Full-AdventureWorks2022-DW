USE [AdventureWorkStaging]
GO

/****** Object:  Table [PRO].[Staging_BOM]    Script Date: 10/15/2025 12:54:50 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PRO].[Staging_BOM](
	[BillOfMaterialsID] [int] NULL,
	[ProductAssemblyID] [int] NULL,
	[ComponentID] [int] NULL,
	[UnitMeasure] [nvarchar](50) NULL,
	[BOMLevel] [smallint] NULL,
	[PerAssemblyQty] [numeric](8, 2) NULL,
	[BOMName] [nvarchar](50) NULL,
	[LocationID] [smallint] NULL
) ON [PRIMARY]
GO


