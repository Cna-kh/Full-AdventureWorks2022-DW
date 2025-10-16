USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[DimSalesReason]    Script Date: 10/15/2025 1:37:47 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[DimSalesReason](
	[SalesReasonID] [int] NULL,
	[Name] [nvarchar](50) NULL,
	[ReasonType] [nvarchar](50) NULL
) ON [PRIMARY]
GO


