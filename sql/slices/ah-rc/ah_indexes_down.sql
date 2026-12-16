-- AH-IDX-1 rollback: removes only the indexes added by ah_indexes_up.sql.
ALTER TABLE auction_house DROP KEY IF EXISTS ah_pick;
ALTER TABLE auction_house DROP KEY IF EXISTS ah_history;
ALTER TABLE auction_house DROP KEY IF EXISTS ah_seller;
