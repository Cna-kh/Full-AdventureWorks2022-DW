USE [AdventureWorkStaging]
GO

/****** Object:  Table [PUR].[Staging_PurchaseDetail]    Script Date: 10/15/2025 12:57:36 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PUR].[Staging_PurchaseDetail](
	[PurchaseOrderID] [int] NULL,
	[PurchaseOrderDetailID] [int] NULL,
	[DueDate] [datetime] NULL,
	[OrderQty] [smallint] NULL,
	[ProductID] [int] NULL,
	[UnitPrice] [money] NULL,
	[LineTotal] [money] NULL,
	[ReceivedQty] [numeric](8, 2) NULL,
	[RejectedQty] [numeric](8, 2) NULL,
	[StockedQty] [numeric](9, 2) NULL,
	[ModifiedDate] [datetime] NULL,
	[St] [smallint] NULL
) ON [PRIMARY]
GO


