/* ================================================================
   Purpose : Compute work hours and salary per (employee, factor, date)
   Inputs  : HumanResources.FactPayCalc (work logs)
             HumanResources.EmployeePayHistory (hourly rates w/ change dates)
             HumanResources.Employee (to map BusinessEntityID -> NationalIDNumber)
   Notes   : Handles overnight shifts; picks the most recent rate effective
             on or before the work date.
   ================================================================= */

WITH PayCalcWithRate AS (
    SELECT
        CAST(A.[Date] AS date) AS WorkingDate,            -- Work calendar date (no time)
        A.NationalIDNumber,                               -- Employee ID in payroll domain
        A.FactorID,                                       -- Pay factor/category (e.g., regular, OT, unpaid)
        B.Rate,                                           -- Hourly rate effective on WorkingDate
        CAST(A.StartTime AS time(0)) AS StartTime,        -- Truncate to seconds
        CAST(A.EndTime   AS time(0)) AS EndTime,          -- Truncate to seconds

        /* -------- WorkHours logic --------
           If EndTime is earlier than StartTime, treat as an overnight shift:
             hours from midnight to EndTime
             + hours from StartTime to end of day
           Else simple difference in whole hours.
           Note: using time(0) keeps integer-hour precision to match Rate * hours.
        ----------------------------------- */
        CASE
            WHEN DATEDIFF(HOUR, A.StartTime, A.EndTime) < 0 THEN
                 DATEDIFF(HOUR, '00:00:00', CAST(A.EndTime AS time(0)))                             -- 00:00 -> EndTime
               + FLOOR(DATEDIFF(MINUTE, CAST(A.StartTime AS time(0)), '23:59:59') / 59.0)          -- StartTime -> 24:00 (approx)
            ELSE
                 DATEDIFF(HOUR, A.StartTime, A.EndTime)                                            -- Same-day shift
        END AS WorkHours
    FROM HumanResources.FactPayCalc AS A
    CROSS APPLY (
        /* Pick the latest rate whose RateChangeDate is on/before A.[Date] */
        SELECT TOP (1) D.Rate
        FROM HumanResources.EmployeePayHistory AS D
        LEFT JOIN HumanResources.Employee AS E
            ON E.BusinessEntityID = D.BusinessEntityID
        WHERE A.[Date] >= D.RateChangeDate
          AND A.NationalIDNumber = E.NationalIDNumber
        ORDER BY D.RateChangeDate DESC
    ) AS B
)
SELECT
    NationalIDNumber,
    FactorID,
    WorkingDate,
    Rate,
    StartTime,
    EndTime,
    WorkHours,
    /* If FactorID = 3 treat as unpaid (e.g., break), else pay = hours * rate */
    CASE WHEN FactorID = 3 THEN 0
         ELSE WorkHours * Rate
    END AS SalaryPaymentAmount
FROM PayCalcWithRate;
