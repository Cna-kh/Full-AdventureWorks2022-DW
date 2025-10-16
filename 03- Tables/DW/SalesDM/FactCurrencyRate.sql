/* ======================================================================
   Purpose
   -------
   Retrieve all historical currency exchange rates from the 
   AdventureWorks2022 database, including:
     • Exchange rate identifiers
     • Currency pair codes
     • Average and end-of-day rates
     • Effective rate dates
   ====================================================================== */

SELECT
    [CurrencyRateID],     -- Unique identifier for each currency rate record
    [CurrencyRateDate],   -- Date when the rate was applicable
    [FromCurrencyCode],   -- Base currency code (e.g., USD)
    [ToCurrencyCode],     -- Target currency code (e.g., EUR)
    [AverageRate],        -- Average rate during the day
    [EndOfDayRate]        -- Exchange rate at the end of the day
FROM [AdventureWorks2022].[Sales].[CurrencyRate];
