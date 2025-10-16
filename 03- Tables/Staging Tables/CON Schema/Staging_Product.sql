USE [AdventureWorkStaging]
GO

/****** Object:  Table [Con].[Staging_Product]    Script Date: 10/15/2025 12:38:50 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [Con].[Staging_Product](
	[ProductID] [int] NULL,
	[ProductName] [nvarchar](50) NULL,
	[ProductNumber] [nvarchar](25) NULL,
	[ProductMake] [varchar](14) NULL,
	[ProductFinishedGoods] [varchar](12) NULL,
	[Color] [nvarchar](15) NULL,
	[SafetyStockLevel] [smallint] NULL,
	[ReorderPoint] [smallint] NULL,
	[StandardCost] [money] NULL,
	[ListPrice] [money] NULL,
	[Size] [nvarchar](5) NULL,
	[Weight] [numeric](8, 2) NULL,
	[WeightUnit] [nvarchar](50) NULL,
	[SizeUnit] [nvarchar](50) NULL,
	[ProductModel] [nvarchar](50) NULL,
	[DaysToManufacture] [int] NULL,
	[ProductLine] [varchar](8) NULL,
	[Class] [varchar](6) NULL,
	[Style] [varchar](9) NULL,
	[ProductSubcategoryID] [int] NULL,
	[SellStartDate] [datetime] NULL,
	[SellEndDate] [datetime] NULL,
	[DiscontinuedDate] [datetime] NULL,
	[ThumbNailPhoto] [varbinary](max) NULL,
	[LargePhoto] [varbinary](max) NULL,
	[WeightUnitMeasureCode] [nchar](3) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


