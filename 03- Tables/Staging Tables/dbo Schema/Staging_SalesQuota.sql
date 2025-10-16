USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_SalesQuota]    Script Date: 10/15/2025 12:43:48 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_SalesQuota](
	[BusinessEntityID] [int] NULL,
	[QuotaDate] [datetime] NULL,
	[SalesQuota] [money] NULL,
	[rowguid] [uniqueidentifier] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


