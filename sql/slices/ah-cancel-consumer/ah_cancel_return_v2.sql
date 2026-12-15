-- AH-TXN-1C DRAFT, versioned successor of the undeployed 1B draft (sql/slices/ah-cancel-txn/ah_cancel_return.sql, NOT modified).
-- It supersedes the 1B draft ONLY for combined testing of the 1B repository and this consumer.
-- NOT APPLIED, NOT IMPORTED, NOT PART OF ANY DUMP. v1 was never applied anywhere, so v2 is the complete
-- definition of the same table: v1 columns and meaning are unchanged (the 1B repository inserts state 0
-- and nothing else), and the consumer columns are nullable/defaulted. Existing tables are untouched.
-- Applying this file is a separate, owner-authorized step (disposable DB first).

CREATE TABLE IF NOT EXISTS `ah_cancel_return` (
  `listing_id`  int(10) unsigned NOT NULL,           -- auction_house.id; one entitlement per listing
  `seller`      int(10) unsigned NOT NULL,           -- immutable snapshot
  `itemid`      smallint(5) unsigned NOT NULL,       -- immutable snapshot
  `stack`       tinyint(1) unsigned NOT NULL,        -- immutable snapshot
  `price`       int(10) unsigned NOT NULL,           -- immutable snapshot
  `listed_at`   int(10) unsigned NOT NULL,           -- auction_house.date of the deleted row
  `state`       tinyint(3) unsigned NOT NULL DEFAULT 0,
      -- 0 UNPAID      no grant attempted, no owner
      -- 1 CLAIMED     one consumer owns it (claim_token); the grant has NOT been attempted
      -- 2 ATTEMPTING  attempt durably recorded BEFORE the inventory adapter is called; a grant may have happened
      -- 3 GRANTED     inventory write confirmed by the adapter and recorded
      -- 4 UNCERTAIN   outcome unknown; NEVER regranted automatically; stranded for owner review (no mutation API in this slice)
  `claim_token` bigint(20) unsigned NULL,            -- identity of the current claim; every transition compares it
  `claimed_at`  int(10) unsigned NULL,
  `grant_slot`  smallint(5) unsigned NULL,           -- DIAGNOSTIC ONLY: reported by the adapter; never proof of identity
  `updated_at`  int(10) unsigned NOT NULL DEFAULT 0, -- last consumer transition (age checks in recovery)
  `created_at`  int(10) unsigned NOT NULL,           -- UNIX_TIMESTAMP() inside the cancelling transaction
  PRIMARY KEY (`listing_id`),
  KEY `seller_state` (`seller`, `state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- Non-destructive disable plan (no data is ever deleted):
--   1. Stop calling the consumer; states 1, 2 and 4 are durable and stay as they are.
--   2. Rows in state 0, 1, 2 and 4 are unpaid or unresolved obligations owed to sellers; never delete them.
--   3. Only after an owner audit may state 3 rows be archived; DROP is never part of this plan.
