USE [AdventureWorkStaging]
GO

/****** Object:  Table [HRS].[Staging_Hiring]    Script Date: 10/15/2025 12:52:03 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [HRS].[Staging_Hiring](
	[JobCandidateID] [int] NULL,
	[BusinessEntityID] [int] NULL,
	[Resume] [xml] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL,
	[JobCandidateKey] [int] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


