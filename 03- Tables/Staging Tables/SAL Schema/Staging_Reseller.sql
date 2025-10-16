USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_Reseller]    Script Date: 10/15/2025 1:39:45 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_Reseller](
	[SalesPersonFullName] [nvarchar](101) NULL,
	[CustomerID] [int] NULL,
	[AccountNumber] [varchar](10) NULL,
	[FirstName] [nvarchar](50) NULL,
	[MiddleName] [nvarchar](50) NULL,
	[LastName] [nvarchar](50) NULL,
	[ResellerName] [nvarchar](50) NULL,
	[AnnualSales] [int] NULL,
	[AnnualRevenue] [int] NULL,
	[BankName] [varchar](100) NULL,
	[BusinessType] [varchar](100) NULL,
	[YearOpened] [int] NULL,
	[ProductLine] [varchar](100) NULL,
	[Brands] [varchar](100) NULL,
	[NumberEmployees] [int] NULL,
	[AddressLine1] [nvarchar](60) NULL,
	[AddressLine2] [nvarchar](60) NULL,
	[PhoneNumber] [nvarchar](25) NULL,
	[StateProvinceID] [int] NULL
) ON [PRIMARY]
GO


