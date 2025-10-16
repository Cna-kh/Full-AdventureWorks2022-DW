/* ======================================================================
   Purpose
   -------
   Retrieve all promotional offers available in the AdventureWorks2022 
   database, including:
     • Promotion details (type, category, description)
     • Discount percentage and quantity limits
     • Offer validity period (start and end dates)
   ====================================================================== */

SELECT
    [SpecialOfferID] AS PromotionID,  -- Unique identifier for the promotion
    [Description],                    -- Description of the special offer
    [DiscountPct],                    -- Discount percentage applied
    [Type],                           -- Type of promotion (e.g., volume, seasonal)
    [Category],                       -- Offer category (e.g., Reseller, Customer)
    [StartDate],                      -- Date the offer becomes effective
    [EndDate],                        -- Date the offer expires
    [MinQty],                         -- Minimum quantity required for eligibility
    [MaxQty]                          -- Maximum quantity eligible for discount
FROM [AdventureWorks2022].[Sales].[SpecialOffer];
