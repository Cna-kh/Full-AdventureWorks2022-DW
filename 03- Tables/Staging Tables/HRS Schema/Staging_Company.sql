USE [AdventureWorkStaging]
GO

/****** Object:  Table [HRS].[Staging_Company]    Script Date: 10/15/2025 12:49:39 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [HRS].[Staging_Company](
	[CompanyName] [nvarchar](100) NULL,
	[CompanyNameDiffLan] [nvarchar](100) NULL
) ON [PRIMARY]
GO


