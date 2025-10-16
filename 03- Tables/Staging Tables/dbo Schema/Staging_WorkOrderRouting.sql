USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_WorkOrderRouting]    Script Date: 10/15/2025 12:44:46 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_WorkOrderRouting](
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


