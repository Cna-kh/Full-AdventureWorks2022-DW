USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_FactEducation]    Script Date: 10/15/2025 12:41:50 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_FactEducation](
	[JobCandidateID] [int] NULL,
	[BusinessEntityID] [int] NULL,
	[Resume] [xml] NULL,
	[ModifiedDate] [datetime] NULL,
	[Status] [smallint] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


