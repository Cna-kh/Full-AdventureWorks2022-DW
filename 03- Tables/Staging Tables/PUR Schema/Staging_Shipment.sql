USE [AdventureWorkStaging]
GO

/****** Object:  Table [PUR].[Staging_Shipment]    Script Date: 10/15/2025 12:58:02 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PUR].[Staging_Shipment](
	[ShipMethodID] [int] NULL,
	[CompanyName] [nvarchar](50) NULL,
	[ShipBase] [money] NULL,
	[ShipRate] [money] NULL
) ON [PRIMARY]
GO


