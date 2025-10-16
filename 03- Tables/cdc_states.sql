USE [ETLDocs]
GO

/****** Object:  Table [dbo].[cdc_states]    Script Date: 10/16/2025 11:15:55 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[cdc_states](
	[name] [nvarchar](256) NOT NULL,
	[state] [nvarchar](256) NOT NULL
) ON [PRIMARY]
GO


