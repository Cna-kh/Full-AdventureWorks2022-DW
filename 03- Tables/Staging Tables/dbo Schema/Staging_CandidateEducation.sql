USE [AdventureWorkStaging]
GO

/****** Object:  Table [dbo].[Staging_CandidateEducation]    Script Date: 10/15/2025 12:41:11 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Staging_CandidateEducation](
	[JobCandidateID] [int] NULL,
	[Level] [nvarchar](max) NULL,
	[Degree] [nvarchar](50) NULL,
	[Major] [nvarchar](50) NULL,
	[School] [nvarchar](100) NULL,
	[CountryRegion] [nvarchar](100) NULL,
	[State] [nvarchar](100) NULL,
	[City] [nvarchar](100) NULL,
	[GPA] [float] NULL,
	[StartDate] [datetime] NULL,
	[EndDate] [datetime] NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


