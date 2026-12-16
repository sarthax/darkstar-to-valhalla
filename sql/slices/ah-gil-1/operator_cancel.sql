-- AH-GIL-1 operator resolution. Use ONLY after confirming the buyer does NOT have the item and the seller was not paid.
-- If the buyer's gil was taken, return it in game separately. Restores the listing and keeps an audit row.
-- Set @listing to the auction_house id first. Does nothing unless the row is quarantined or stuck (state 2 or 4).
START TRANSACTION;
SELECT id FROM auction_house WHERE id = @listing AND sale = 0 FOR UPDATE;
INSERT INTO ah_purchase_abort (listing_id, buyer, vendor, itemid, stack, price, created_at, aborted_at)
  SELECT r.listing_id, r.seller, r.vendor, r.itemid, r.stack, r.price, r.created_at, UNIX_TIMESTAMP()
  FROM ah_purchase_return r JOIN auction_house a ON a.id = r.listing_id
  WHERE r.listing_id = @listing AND r.state IN (2, 4) AND a.sale = 0 FOR UPDATE;
UPDATE auction_house a JOIN ah_purchase_return r ON r.listing_id = a.id SET a.buyer_name = NULL
  WHERE a.id = @listing AND a.sale = 0 AND r.state IN (2, 4);
DELETE FROM ah_purchase_return WHERE listing_id = @listing AND state IN (2, 4)
  AND EXISTS (SELECT 1 FROM auction_house a WHERE a.id = @listing AND a.sale = 0 AND a.buyer_name IS NULL);
COMMIT;
