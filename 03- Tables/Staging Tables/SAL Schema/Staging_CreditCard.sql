USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_CreditCard]    Script Date: 10/15/2025 1:38:31 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_CreditCard](
	[CreditCardID] [int] NULL,
	[CardType] [nvarchar](50) NULL,
	[CardNumber] [nvarchar](25) NULL,
	[ExpMonth] [tinyint] NULL,
	[ExpYear] [smallint] NULL
) ON [PRIMARY]
GO


