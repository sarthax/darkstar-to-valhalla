# AH-BUY-1: blind-auction purchase pricing with a durable purchase obligation

Branch `codex/ah-buy-1`, base `codex/ah-exp-1`. Draft; not merged, not deployed. Off by default (`ah_purchase_ledger=0`).

## Semantics (owner decision)
- The client-submitted **bid** is the transaction price, validated server-side.
- The seller's **asking price** is the minimum acceptable bid (`price <= bid`).
- Selection: lowest asking price among unsold listings of that item/stack; ties: oldest `date`, then lowest `id`.
- `auction_house.price` keeps the asking price; `auction_house.sale` records the bid.
- Buyer debit, seller credit (existing `auction_house_buy` trigger, `NEW.sale`) and the obligation all use the same bid. The listing price is never substituted.

## Design
1. `ah_purchase::Repository::buy`: one InnoDB transaction on a managed handle. Locked select (`FOR UPDATE`), conditional UPDATE (`buyer_name IS NULL AND sale = 0`, must affect 1 row), insert of an `ah_purchase_return` obligation row, commit. Seller proceeds are inserted by the existing trigger inside the same transaction.
2. Unknown commit outcome -> `reconcile` from a fresh session with locking reads (Committed / not committed / Inconsistent). Never replayed blindly.
3. The existing consumer (#95), now parameterised by table name and by a gil `amount`, drives the buyer side: claim -> attempt -> adapter (gil debit, then item add) -> granted. Ambiguous outcomes land in state 4 (UNCERTAIN) and are never repeated or refunded automatically.
4. A sold-but-not-yet-delivered purchase is completed by `sweepBuyer` the next time the buyer opens the AH.
5. Fail closed: admission requires `auction_house`, `delivery_box` and `ah_purchase_return` to be InnoDB, required columns, and the triggers `auction_house_buy` and `delivery_box_insert`. No MyISAM fallback.
6. `ah_purchase_return.seller` holds the RECIPIENT (the buyer); `vendor` holds the listing seller; `price` = bid; `asking` = original price.

Deployment: apply `sql/slices/ah-buy-1/ah_purchase_return.sql` (new table only; no existing table is altered), verify engines with the queries in `docs/slices/ah-exp-1/DEPLOYMENT-PREREQUISITES.md`, then set `ah_purchase_ledger: 1`.

## Qualification (disposable MariaDB 12.3, loopback, generated credentials, synthetic data; real repository + consumer + real DSSearch build)
`tools/tests/ah-buy/` (client, orchestrator, runner). Result: **199/199 pass** (`receipts/live-results.json`).

| Area | Result |
|---|---|
| Admission: healthy; MyISAM purchase table, MyISAM delivery_box, missing trigger, missing table | refused, nothing mutated |
| Exact bid, overbid (sold at bid, asking kept, debit = credit = bid), underbid, zero bid | pass |
| Lowest price; ties oldest-then-id | pass |
| Insufficient gil; full bag (refused pre-commit); bag filled after precheck -> owed, completed once later | pass |
| Concurrent buyers (1 listing -> 1 sale; 2 listings -> 1 each) | pass |
| Purchase vs cancel, 10 alternating-order rounds (1 purchase / 9 cancel wins) | exactly one wins each, no double rows |
| Purchase vs real DSSearch expiry, 6 rounds, both queue orders (3 sold / 3 expired) | exactly one wins each, item in one place |
| Duplicate delivery / duplicate identical buy | granted once; no second debit |
| Death after sale / before debit / after debit / after item; restart recovery; failed item add | never repeated; ambiguous rows quarantined (state 4) |
| Lost ack -> reconciled Committed; dropped COMMIT -> reconciled not committed; lost state-3 ack | pass |
| Ledger connection never names `char_inventory` | pass |

Gil and item conservation are asserted after every scenario. For state-2/4 rows the debit may or may not have happened; the check accepts either and the row stays quarantined for the owner.

Mutation check (`receipts/mutation-*.txt`): temporarily selling at the asking price and ordering by id only made 12 checks fail (PB02, PB04, PB05a, PB08, PB10 args); reverted, 199/199.

Offline regression: consumer 217/0, adapter 13/0, scope scan clean. Release x64 DSGame build clean.

## Not done / limitations
- **Handler-level headless run (real DSGame + bots, packet 0x0E with `ah_purchase_ledger=1`) was NOT run.** The handler branch and `buyItem`/`sweepBuyer` compile but are exercised only through the model adapter. The production adapter's `UpdateItem`/`AddItem` path needs that run before any rollout. Recommended next assignment: AH-BUY-2 (headless handler qualification).
- Applies to the legacy handler only; paged read-only mode still refuses purchases.
- State-4 rows have no operator resolve tooling.
- Pending purchase UX: buyer sees a refusal plus a chat notice; completion happens on next AH open.
- Self-purchase not blocked. Delivery box capacity unverified. Sold-at-zero legacy rows remain cancelable on the legacy cancel path.
- Process death mid-transaction against InnoDB (real kill) not tested; covered only by orchestrated client death between steps.
- AH-IDX-1 (indexes, needs owner-approved migration) and AH-EXP-1 outstanding items remain.
