USE [AdventureWorkStaging]
GO

/****** Object:  Table [PRO].[Staging_WorkOrderRouting]    Script Date: 10/15/2025 12:56:37 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [PRO].[Staging_WorkOrderRouting](
	[WorkOrderID] [int] NULL,
	[ProductID] [int] NULL,
	[OperationSequence] [smallint] NULL,
	[LocationID] [smallint] NULL,
	[ScheduledStartDate] [datetime] NULL,
	[ScheduledEndDate] [datetime] NULL,
	[ActualStartDate] [datetime] NULL,
	[ActualEndDate] [datetime] NULL,
	[ActualResourceHrs] [numeric](9, 4) NULL,
	[PlannedCost] [money] NULL,
	[ActualCost] [money] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


