/* ======================================================================
   Purpose
   -------
   Retrieve all credit card records from the AdventureWorks2022 database,
   including:
     • Card type (e.g., Visa, MasterCard)
     • Card number
     • Expiration month and year
   ====================================================================== */

SELECT
    [CreditCardID],   -- Unique identifier for the credit card record
    [CardType],       -- Type of credit card (e.g., Visa, MasterCard)
    [CardNumber],     -- Credit card number (stored as plain text)
    [ExpMonth],       -- Expiration month of the card
    [ExpYear]         -- Expiration year of the card
FROM [AdventureWorks2022].[Sales].[CreditCard];
