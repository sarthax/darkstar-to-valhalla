-- AH-GIL-1 operator resolution. Use ONLY after confirming the buyer WAS charged and HAS the item (character inventory).
-- Marks the purchase delivered; the next sweep (zone-in of buyer or seller, or DSGame start) pays the seller once.
-- Set @listing to the auction_house id first. Does nothing unless the row is quarantined or stuck (state 2 or 4).
UPDATE ah_purchase_return SET state = 3, updated_at = UNIX_TIMESTAMP() WHERE listing_id = @listing AND state IN (2, 4);
