USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_PaymentHistory]    Script Date: 10/15/2025 12:43:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_PaymentHistory](
	[BusinessEntityID] [int] NULL,
	[RateChangeDate] [datetime] NULL,
	[Rate] [money] NULL,
	[PayFrequency] [tinyint] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


