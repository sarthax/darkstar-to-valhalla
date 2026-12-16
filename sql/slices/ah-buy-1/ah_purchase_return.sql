-- AH-BUY-1: durable purchase obligation. NOT APPLIED, NOT IMPORTED, NOT PART OF ANY DUMP.
-- Same state machine and columns as ah_cancel_return (v2) so the qualified obligation consumer runs on it unchanged.
-- Column meanings that differ:
--   seller  = RECIPIENT of the obligation, i.e. the BUYER (column name kept for the shared consumer)
--   price   = the validated BID: the amount debited from the buyer and credited to the seller (immutable)
--   asking  = the seller's original asking price (immutable); the bid is never silently replaced by it
--   vendor  = the listing's seller (character that was credited)
-- AH-GIL-1: the row is created in the same transaction that RESERVES the listing (buyer_name set, sale 0). The listing
-- is marked sold, and the seller paid, only after the obligation reaches state 3. Requires auction_house, delivery_box and this table to be InnoDB. Applying this file is a separate,
-- owner-authorized step (disposable database first). The table is new; no existing table is altered.

CREATE TABLE IF NOT EXISTS `ah_purchase_return` (
  `listing_id`  int(10) unsigned NOT NULL,           -- auction_house.id; one purchase obligation per listing
  `seller`      int(10) unsigned NOT NULL,           -- RECIPIENT (buyer charid)
  `itemid`      smallint(5) unsigned NOT NULL,
  `stack`       tinyint(1) unsigned NOT NULL,
  `price`       int(10) unsigned NOT NULL,           -- validated bid (gil debited from the buyer, credited to the seller)
  `asking`      int(10) unsigned NOT NULL,           -- original asking price, kept separately
  `vendor`      int(10) unsigned NOT NULL,           -- listing seller charid
  `listed_at`   int(10) unsigned NOT NULL,
  `state`       tinyint(3) unsigned NOT NULL DEFAULT 0,
      -- 0 UNPAID (owed)  1 CLAIMED  2 ATTEMPTING  3 GRANTED (gil debited AND item added)  4 UNCERTAIN (never repeated)
  `claim_token` bigint(20) unsigned NULL,
  `claimed_at`  int(10) unsigned NULL,
  `grant_slot`  smallint(5) unsigned NULL,           -- diagnostic only
  `updated_at`  int(10) unsigned NOT NULL DEFAULT 0,
  `created_at`  int(10) unsigned NOT NULL,
  `settled`     tinyint(1) unsigned NOT NULL DEFAULT 0, -- AH-GIL-1: seller paid (keeps the settlement sweep small)
  `open_buyer`  int(10) unsigned AS (IF(`state` <> 3, `seller`, NULL)) STORED, -- AH-GIL-1: one open purchase per buyer
  PRIMARY KEY (`listing_id`),
  UNIQUE KEY `one_open_per_buyer` (`open_buyer`),
  KEY `recipient_state` (`seller`, `state`),
  KEY `state_vendor` (`state`, `vendor`),
  KEY `unsettled` (`state`, `settled`, `vendor`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- AH-GIL-1: audit of reservations cancelled before any gil, item or proceeds moved.
CREATE TABLE IF NOT EXISTS `ah_purchase_abort` (
  `id`          int(10) unsigned NOT NULL AUTO_INCREMENT,
  `listing_id`  int(10) unsigned NOT NULL,
  `buyer`       int(10) unsigned NOT NULL,
  `vendor`      int(10) unsigned NOT NULL,
  `itemid`      smallint(5) unsigned NOT NULL,
  `stack`       tinyint(1) unsigned NOT NULL,
  `price`       int(10) unsigned NOT NULL,
  `created_at`  int(10) unsigned NOT NULL,
  `aborted_at`  int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `listing` (`listing_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- Non-destructive disable plan: stop calling the purchase path; rows in states 0, 1, 2 and 4 are unpaid or unresolved
-- obligations and are never deleted. State 3 rows may be archived only after an owner audit.

-- AH release schema version, checked by tools/ah_recovery.py preflight before the switches are turned on.
CREATE TABLE IF NOT EXISTS `ah_schema_version` (
  `component` varchar(16) NOT NULL,
  `version`   int(10) unsigned NOT NULL,
  PRIMARY KEY (`component`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
REPLACE INTO `ah_schema_version` VALUES ('ah_purchase', 2);
