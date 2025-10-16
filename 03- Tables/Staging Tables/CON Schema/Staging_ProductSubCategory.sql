USE [AdventureWorkStaging]
GO

/****** Object:  Table [Con].[Staging_ProductSubCategory]    Script Date: 10/15/2025 12:39:18 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [Con].[Staging_ProductSubCategory](
	[ProductSubcategoryID] [int] NULL,
	[ProductCategoryID] [int] NULL,
	[ProductSubCategoryName] [nvarchar](50) NULL
) ON [PRIMARY]
GO


