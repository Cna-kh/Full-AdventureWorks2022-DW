USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_TransactionHistory]    Script Date: 10/15/2025 12:44:17 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_TransactionHistory](
	[TransactionID] [int] NULL,
	[ProductID] [int] NULL,
	[ReferenceOrderID] [int] NULL,
	[ReferenceOrderLineID] [int] NULL,
	[TransactionDate] [datetime] NULL,
	[TransactionType] [nvarchar](1) NULL,
	[Quantity] [int] NULL,
	[ActualCost] [money] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


