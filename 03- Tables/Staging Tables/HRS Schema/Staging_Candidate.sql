USE [AdventureWorkStaging]
GO

/****** Object:  Table [HRS].[Staging_Candidate]    Script Date: 10/15/2025 12:48:53 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [HRS].[Staging_Candidate](
	[JobCandidateID] [int] NULL,
	[Skills] [nvarchar](max) NULL,
	[CountryRegion] [nvarchar](100) NULL,
	[State] [nvarchar](100) NULL,
	[City] [nvarchar](100) NULL,
	[IsHired] [int] NULL,
	[Prefix] [nvarchar](30) NULL,
	[FirstName] [nvarchar](30) NULL,
	[MiddleName] [nvarchar](30) NULL,
	[LastName] [nvarchar](30) NULL,
	[AddressType] [nvarchar](30) NULL
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO


