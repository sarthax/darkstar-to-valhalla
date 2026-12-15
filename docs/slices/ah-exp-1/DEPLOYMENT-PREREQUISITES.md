# AH-EXP-1 deployment prerequisites and verification (owner decisions recorded)

## Owner decisions
- The fail-closed InnoDB requirement for `auction_house` and `delivery_box` is retained. No non-atomic MyISAM fallback will be implemented.
- All four successful runtime checks and both pre-fix race reproductions are preserved as receipts (`receipts/fixed-results.json`, `receipts/repro-unfixed-results.json`).
- PR #99 stays open for independent review.

## Prerequisite
Auto-expiry runs only when both tables are InnoDB. Otherwise every tick logs `AH expiry skipped: auction_house and delivery_box must both be InnoDB for an atomic return` and expires nothing; listings stay up and no item is at risk. Converting a table is an owner-authorized migration and is not part of this slice.

## Read-only verification queries (safe to run on any server; they change nothing)
```sql
-- Both rows must show InnoDB.
SELECT table_name, engine
FROM information_schema.tables
WHERE table_schema = DATABASE() AND table_name IN ('auction_house', 'delivery_box');

-- Expect 2.
SELECT COUNT(*) AS innodb_tables
FROM information_schema.tables
WHERE table_schema = DATABASE() AND table_name IN ('auction_house', 'delivery_box') AND engine = 'InnoDB';

-- Triggers the sale and delivery paths depend on (expect auction_house_buy and delivery_box_insert).
SELECT trigger_name, event_object_table FROM information_schema.triggers
WHERE trigger_schema = DATABASE() AND trigger_name IN ('auction_house_buy', 'delivery_box_insert');
```
After deployment, the search-server log line `Sent N expired auction house items back to sellers (S skipped as no longer expired, R rolled back)` confirms the task is running; an `AH expiry skipped` error means the prerequisite is not met.

## Outstanding qualification items (not yet covered)
1. **Process death mid-transaction:** killing the search server or the database connection between the delivery insert and the commit has not been injected. The mechanism is InnoDB rollback; it still needs a runtime check.
2. **Delivery box capacity:** the `delivery_box_insert` trigger assigns slot `MAX+1` with no cap; behaviour when a seller's box is full, and whether the client can reach those slots, is unverified.
3. **Large-backlog performance:** only 200 listings are processed per tick, and the candidate scan uses `datediff(now(), from_unixtime(date))` with no usable index; behaviour and lock duration on a large `auction_house` are unmeasured (AH-IDX-1).
