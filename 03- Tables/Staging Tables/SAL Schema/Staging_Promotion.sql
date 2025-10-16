USE [AdventureWorkStaging]
GO

/****** Object:  Table [SAL].[Staging_Promotion]    Script Date: 10/15/2025 1:39:35 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [SAL].[Staging_Promotion](
	[PromotionID] [int] NULL,
	[Description] [nvarchar](255) NULL,
	[DiscountPct] [money] NULL,
	[Type] [nvarchar](50) NULL,
	[Category] [nvarchar](50) NULL,
	[StartDate] [datetime] NULL,
	[EndDate] [datetime] NULL,
	[MinQty] [int] NULL,
	[MaxQty] [int] NULL
) ON [PRIMARY]
GO


