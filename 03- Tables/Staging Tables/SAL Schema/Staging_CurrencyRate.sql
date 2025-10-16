USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_CurrencyRate]    Script Date: 10/15/2025 1:38:51 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_CurrencyRate](
	[CurrencyRateID] [int] NULL,
	[CurrencyRateDate] [datetime] NULL,
	[FromCurrencyCode] [nvarchar](3) NULL,
	[ToCurrencyCode] [nvarchar](3) NULL,
	[AverageRate] [money] NULL,
	[EndOfDayRate] [money] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


