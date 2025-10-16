USE [AdventureWorkStaging]
GO

/****** Object:  Table [HRS].[Staging_Compensation]    Script Date: 10/15/2025 12:50:01 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [HRS].[Staging_Compensation](
	[Date] [date] NULL,
	[NationalIDNumber] [nvarchar](50) NULL,
	[FactorID] [int] NULL,
	[StartTime] [time](0) NULL,
	[EndTime] [time](0) NULL,
	[Status] [smallint] NULL
) ON [PRIMARY]
GO


