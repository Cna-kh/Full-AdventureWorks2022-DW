USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_SalesTaxRate]    Script Date: 10/15/2025 1:40:39 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_SalesTaxRate](
	[SalesTaxRateID] [int] NULL,
	[StateProvinceID] [int] NULL,
	[TaxType] [tinyint] NULL,
	[TaxRate] [money] NULL,
	[TaxName] [nvarchar](50) NULL
) ON [PRIMARY]
GO


