USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_WorkOrder]    Script Date: 10/15/2025 12:44:25 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_WorkOrder](
	[WorkOrderID] [int] NULL,
	[ProductID] [int] NULL,
	[OrderQty] [int] NULL,
	[StockedQty] [int] NULL,
	[ScrappedQty] [smallint] NULL,
	[StartDate] [datetime] NULL,
	[EndDate] [datetime] NULL,
	[DueDate] [datetime] NULL,
	[ScrapReasonID] [smallint] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


