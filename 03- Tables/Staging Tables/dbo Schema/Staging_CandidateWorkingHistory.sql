USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_CandidateWorkingHistory]    Script Date: 10/15/2025 12:41:23 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_CandidateWorkingHistory](
	[JobCandidateID] [int] NULL,
	[BusinessEntityID] [int] NULL,
	[Resume] [xml] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


