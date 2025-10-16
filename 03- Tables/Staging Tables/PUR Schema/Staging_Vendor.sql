USE [AdventureWorkStaging]
GO

/****** Object:  Table [PUR].[Staging_Vendor]    Script Date: 10/15/2025 12:58:09 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PUR].[Staging_Vendor](
	[VendorID] [int] NULL,
	[AccountNumber] [nvarchar](15) NULL,
	[VendorName] [nvarchar](50) NULL,
	[CreditRating] [varchar](13) NULL,
	[PreferredVendorStatus] [varchar](12) NULL,
	[ActiveFlag] [varchar](9) NULL,
	[StateProvinceID] [int] NULL
) ON [PRIMARY]
GO


