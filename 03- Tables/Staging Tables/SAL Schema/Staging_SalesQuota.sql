USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_SalesQuota]    Script Date: 10/15/2025 1:40:15 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_SalesQuota](
	[EmployeeKey] [int] NULL,
	[QuotaDate] [datetime] NULL,
	[SalesQuota] [money] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


