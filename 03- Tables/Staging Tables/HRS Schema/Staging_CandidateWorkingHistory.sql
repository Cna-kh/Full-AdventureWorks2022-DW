USE [AdventureWorkStaging]
GO

/****** Object:  Table [HRS].[Staging_CandidateWorkingHistory]    Script Date: 10/15/2025 12:49:21 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [HRS].[Staging_CandidateWorkingHistory](
	[JobCandidateID] [int] NULL,
	[BusinessEntityID] [int] NULL,
	[Resume] [xml] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL,
	[JobCandidateKey] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


