USE [AdventureWorkStaging]
GO

/****** Object:  Table [HRS].[Staging_FactEducation]    Script Date: 10/15/2025 12:51:28 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [HRS].[Staging_FactEducation](
	[JobCandidateKey] [int] NULL,
	[BusinessEntityID] [int] NULL,
	[Resume] [xml] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


