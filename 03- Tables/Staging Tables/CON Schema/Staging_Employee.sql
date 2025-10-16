USE [AdventureWorkStaging]
GO

/****** Object:  Table [Con].[Staging_Employee]    Script Date: 10/15/2025 12:38:35 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [Con].[Staging_Employee](
	[NationalIDNumber] [nvarchar](15) NULL,
	[StateProvinceID] [int] NULL,
	[FirstName] [nvarchar](50) NULL,
	[MiddleName] [nvarchar](50) NULL,
	[LastName] [nvarchar](50) NULL,
	[Suffix] [nvarchar](10) NULL,
	[BirthDate] [date] NULL,
	[OrganizationLevel] [smallint] NULL,
	[DepartmentID] [smallint] NULL,
	[JobTitle] [nvarchar](50) NULL,
	[MaritalStatus] [nvarchar](1) NULL,
	[Gender] [nvarchar](1) NULL,
	[HireDate] [date] NULL,
	[BargainingFlag] [varchar](14) NULL,
	[VacationHours] [smallint] NULL,
	[SickLeaveHours] [smallint] NULL,
	[CurrentStatus] [varchar](9) NULL,
	[EmailAddress] [nvarchar](50) NULL,
	[PhoneNumber] [nvarchar](25) NULL,
	[AddressLine1] [nvarchar](60) NULL,
	[AddressLine2] [nvarchar](60) NULL,
	[WrokingStartDate] [datetime] NULL,
	[WorkingEndDate] [datetime] NULL,
	[BusinessEntityID] [int] NULL
) ON [PRIMARY]
GO


