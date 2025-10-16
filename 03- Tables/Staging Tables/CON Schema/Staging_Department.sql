USE [AdventureWorkStaging]
GO

/****** Object:  Table [Con].[Staging_Department]    Script Date: 10/15/2025 12:37:28 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [Con].[Staging_Department](
	[DepartmentID] [smallint] NULL,
	[DepartmentName] [nvarchar](50) NULL,
	[DepartmentGroupName] [nvarchar](50) NULL
) ON [PRIMARY]
GO


