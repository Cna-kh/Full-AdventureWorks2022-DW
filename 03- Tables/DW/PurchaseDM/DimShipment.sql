/* ======================================================================
   Purpose
   -------
   Retrieve all shipping methods and their associated base and rate costs
   from the Purchasing.ShipMethod table.
   ====================================================================== */

SELECT
    ShipMethodID,          -- Unique identifier for the shipping method
    Name AS CompanyName,   -- Name of the shipping company or method
    ShipBase,              -- Fixed base charge for the shipment
    ShipRate               -- Variable rate applied to the shipment
FROM Purchasing.ShipMethod;
