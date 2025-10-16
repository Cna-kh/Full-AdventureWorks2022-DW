USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_SalesReason]    Script Date: 10/15/2025 1:40:27 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_SalesReason](
	[SalesReasonID] [int] NULL,
	[Name] [nvarchar](50) NULL,
	[ReasonType] [nvarchar](50) NULL
) ON [PRIMARY]
GO


