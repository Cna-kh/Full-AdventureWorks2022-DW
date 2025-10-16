USE [AdventureWorkStaging]
GO

/****** Object:  Table [HRS].[Staging_TransactionArchive]    Script Date: 10/15/2025 12:53:39 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [HRS].[Staging_TransactionArchive](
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


