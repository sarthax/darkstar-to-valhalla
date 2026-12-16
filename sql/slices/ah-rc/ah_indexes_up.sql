-- AH-IDX-1: OPTIONAL secondary indexes for auction_house. Adds indexes only; no column or row changes. Safe to skip.
-- Apply with the servers stopped, after a backup. Roll back with ah_indexes_down.sql. Re-running is harmless.
ALTER TABLE auction_house ADD KEY IF NOT EXISTS ah_pick (itemid, stack, buyer_name, sale, price, date);
ALTER TABLE auction_house ADD KEY IF NOT EXISTS ah_history (itemid, stack, sell_date);
ALTER TABLE auction_house ADD KEY IF NOT EXISTS ah_seller (seller, sale);
