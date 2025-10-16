USE [AdventureWorkStaging]
GO

/****** Object:  Table [PUR].[Staging_PurchaseHeader]    Script Date: 10/15/2025 12:57:47 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PUR].[Staging_PurchaseHeader](
	[PurchaseOrderID] [int] NULL,
	[RevisionNumber] [tinyint] NULL,
	[Status] [tinyint] NULL,
	[EmployeeID] [int] NULL,
	[VendorID] [int] NULL,
	[ShipMethodID] [int] NULL,
	[OrderDate] [datetime] NULL,
	[ShipDate] [datetime] NULL,
	[SubTotal] [money] NULL,
	[TaxAmt] [money] NULL,
	[Freight] [money] NULL,
	[TotalDue] [money] NULL,
	[ModifiedDate] [datetime] NULL,
	[St] [smallint] NULL
) ON [PRIMARY]
GO


