USE [AdventureWorkStaging]
GO

/****** Object:  Table [PUR].[Staging_ProductVendor]    Script Date: 10/15/2025 12:57:21 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PUR].[Staging_ProductVendor](
	[ProductID] [int] NULL,
	[BusinessEntityID] [int] NULL,
	[AverageLeadTime] [int] NULL,
	[StandardPrice] [money] NULL,
	[LastReceiptCost] [money] NULL,
	[LastReceiptDate] [datetime] NULL,
	[MinOrderQty] [int] NULL,
	[MaxOrderQty] [int] NULL,
	[OnOrderQty] [int] NULL,
	[UnitMeasureCode] [nvarchar](3) NULL
) ON [PRIMARY]
GO


