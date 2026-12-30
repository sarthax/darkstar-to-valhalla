-- AH-TXN-1B DRAFT. NOT APPLIED, NOT IMPORTED, NOT PART OF ANY DUMP.
-- Additive InnoDB table holding one durable item-return OBLIGATION per cancelled
-- auction listing. It is not an inventory grant. Existing tables (auction_house
-- InnoDB, char_inventory/delivery_box MyISAM), triggers and settings are untouched.
-- Applying this file is a separate, owner-authorized step (disposable DB first).

CREATE TABLE IF NOT EXISTS `ah_cancel_return` (
  `listing_id` int(10) unsigned NOT NULL,          -- auction_house.id; one entitlement per listing
  `seller`     int(10) unsigned NOT NULL,          -- immutable snapshot
  `itemid`     smallint(5) unsigned NOT NULL,      -- immutable snapshot
  `stack`      tinyint(1) unsigned NOT NULL,       -- immutable snapshot
  `price`      int(10) unsigned NOT NULL,          -- immutable snapshot
  `listed_at`  int(10) unsigned NOT NULL,          -- auction_house.date of the deleted row
  `state`      tinyint(3) unsigned NOT NULL DEFAULT 0,  -- 0 = pending return; later states belong to the consumer slice
  `created_at` int(10) unsigned NOT NULL,          -- UNIX_TIMESTAMP() inside the cancelling transaction
  PRIMARY KEY (`listing_id`),
  KEY `seller_state` (`seller`, `state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- Non-destructive disable plan (no data is ever deleted by the plan):
--   1. Stop calling the repository (it is not wired into gameplay by this slice).
--   2. Leave rows in place: each pending row is an unpaid obligation owed to a seller.
--   3. Only after a consumer has moved every row to a terminal state (and an owner
--      has audited them) may the table be archived; DROP is never part of this plan.
-- Schema admission (Repository::admitSchema) refuses to run unless both tables are
-- InnoDB, the primary key is exactly listing_id and the required columns exist.
