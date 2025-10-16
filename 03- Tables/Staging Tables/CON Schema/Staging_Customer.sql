USE [AdventureWorkStaging]
GO

/****** Object:  Table [Con].[Staging_Customer]    Script Date: 10/15/2025 12:35:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [Con].[Staging_Customer](
	[rn] [bigint] NULL,
	[CustomerID] [int] NULL,
	[AccountNumber] [varchar](10) NULL,
	[FirstName] [nvarchar](50) NULL,
	[MiddleName] [nvarchar](50) NULL,
	[LastName] [nvarchar](50) NULL,
	[PhoneNumber] [nvarchar](25) NULL,
	[PhoneNumberTypeID] [int] NULL,
	[TotalPurchaseYTD] [numeric](18, 3) NULL,
	[DateFirstPurchase] [date] NULL,
	[BirthDate] [date] NULL,
	[MaritalStatus] [varchar](1) NULL,
	[YearlyIncome] [varchar](100) NULL,
	[Gender] [varchar](1) NULL,
	[TotalChildren] [int] NULL,
	[NumberChildrenAtHome] [int] NULL,
	[Education] [varchar](50) NULL,
	[Occupation] [varchar](50) NULL,
	[HomeOwnerFlag] [bit] NULL,
	[NumberCarsOwned] [smallint] NULL,
	[CommuteDistance] [varchar](20) NULL,
	[EmailAddress] [nvarchar](50) NULL,
	[AddressLine1] [nvarchar](60) NULL,
	[AddressLine2] [nvarchar](60) NULL,
	[StateProvinceID] [int] NULL,
	[AddressTypeID] [int] NULL
) ON [PRIMARY]
GO


