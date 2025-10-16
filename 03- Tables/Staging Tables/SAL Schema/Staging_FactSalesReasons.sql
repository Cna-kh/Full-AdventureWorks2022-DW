USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_FactSalesReasons]    Script Date: 10/15/2025 1:39:01 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_FactSalesReasons](
	[SalesOrderID] [int] NULL,
	[SalesReasonID] [int] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


