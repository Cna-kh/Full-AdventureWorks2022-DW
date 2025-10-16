USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_Address]    Script Date: 10/15/2025 1:38:18 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_Address](
	[AddressID] [int] NULL,
	[AddressLine1] [nvarchar](60) NULL,
	[AddressLine2] [nvarchar](60) NULL,
	[City] [nvarchar](30) NULL,
	[StateProvinceID] [int] NULL,
	[PostalCode] [nvarchar](15) NULL
) ON [PRIMARY]
GO


