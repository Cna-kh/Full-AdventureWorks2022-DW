USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_Currency]    Script Date: 10/15/2025 1:38:42 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_Currency](
	[CurrencyCode] [nvarchar](3) NULL,
	[Name] [nvarchar](50) NULL
) ON [PRIMARY]
GO


