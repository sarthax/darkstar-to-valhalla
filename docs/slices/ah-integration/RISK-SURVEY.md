# AH purchase / proceeds / delivery / scalability risk survey (roadmap priority 5)

Method: static reading of `SmallPacket0x04E` (sell 0x0B, buy 0x0E), `sql/triggers.sql`, `sql/auction_house.sql`, `CDataLoader::ExpireAHItems` (search server) and the new cancel code, at `codex/ah-integration-1`. **Nothing here was run**; every item is code analysis and must be reproduced on a disposable stack before it is treated as a defect. No code was changed.

## How the money and items flow today
- Sell: `INSERT auction_house`, then remove item and fee from the bag (separate statements, no transaction).
- Buy: one `UPDATE auction_house SET buyer_name, sale=<client price>, sell_date ... ORDER BY price LIMIT 1`. The BEFORE UPDATE trigger `auction_house_buy` pays the seller by inserting a gil row (item 0xFFFF, quantity = `sale`) into the seller's `delivery_box` in the same statement. Then `AddItem` to the buyer, then the buyer's gil is deducted.
- Expiry: search-server task selects listings older than `expire_days` with no buyer, inserts a `delivery_box` row for the seller, then deletes the listing.

## Ranked findings (H = can create or destroy items/gil, M = inconsistency or lost goods, L = performance/hygiene)
| # | Sev | Finding | Why |
|---|---|---|---|
| 1 | H | Zero-price listing stays cancelable after it sells | Sell path has no price bounds. A sale at price 0 sets `buyer_name` but leaves `sale = 0`, so the trigger pays nothing and every "unsold" test (`sale = 0`) still matches. The seller can then cancel (legacy, paged and my ledger path all test `sale = 0`, none test `buyer_name`) and get the item back after the buyer also received it. Fix: reject price 0 on sell and add `buyer_name IS NULL` to the cancel delete. |
| 2 | H | Expiry races buy and cancel | `ExpireAHItems` snapshots rows, then per row inserts to `delivery_box` and `DELETE ... WHERE id = %u` with no `buyer_name IS NULL`/affected-row check. If a buyer or a cancel wins between the snapshot and the delete, the seller still gets the item (plus proceeds or the cancel return) and the buyer keeps theirs. |
| 3 | H | Expiry insert + delete not atomic | If the DELETE fails or the process dies after the INSERT, the next tick delivers the same listing again; repeats every interval while the delete keeps failing. Needs one transaction (InnoDB `auction_house`, but check `delivery_box` engine) or an idempotency key. |
| 4 | H | Buy is not atomic across the sale and the buyer's grant | The sale UPDATE (and seller payout) commits first; `AddItem` and the gil deduction follow. A crash in between pays the seller and gives the buyer nothing and charges nothing. `AddItem` returning `ERROR_SLOTID` after a successful UPDATE ends the handler silently: sold, seller paid, buyer neither item nor message. This is the same uncertain-persistence class as cancel; a ledger-style obligation (sale row = durable claim, grant idempotent) fits. |
| 5 | M | Buyer is charged the client's price, not the listing price | `sale` and the debit use the client-supplied `price`, while the row matched is the cheapest with `price <= client price`. A stale client overpays and the seller receives the overpayment. Decide whether to charge the matched row's price. |
| 6 | M | Sell is not atomic | Listing inserted before the item and fee are removed; a crash leaves the item in the bag and on the AH (duplicate). The fee check also precedes the insert but the fee is taken after it. |
| 7 | M | Delivery box capacity unbounded | Trigger `delivery_box_insert` assigns slot `MAX+1` with no cap; the client shows a fixed number of slots, so proceeds or returned items past the cap may be unreachable. Related to the owner's "Valhalla delivery fallback" question; unverified. |
| 8 | M | Self-purchase and seller-price rules unchecked | Buy does not exclude the buyer's own listings; no price floor/ceiling. Policy decision, not a defect by itself. |
| 9 | M | Listing limit uses stale in-memory history | `m_ah_history.size()` is a cached 7-row list, so the limit can be exceeded across sessions or concurrent sells (legacy mode). |
| 10 | L | No index for seller, date or sold state | Only `KEY itemid`. Per-seller history/pages (`WHERE seller = ? AND sale = 0 ORDER BY id`) and the expiry scan (`datediff(now(), from_unixtime(date))`, not index-usable) scan the table. Paged display uses `OFFSET`, which degrades on deep pages. Already noted in the pagination roadmap (#88). |
| 11 | L | Expiry runs on a second connection inside the search server with no row limit | One tick can hold a large result set and issue one INSERT + DELETE per row without a batch bound. |

## Interaction with the new cancel work
- Findings 1 and 2 touch the cancel path directly: the ledger repository's DELETE also lacks `buyer_name IS NULL`. The repository is a qualified, published predecessor file; a one-clause change should be a successor slice with its own tests, not an edit in place.
- Expiry bypasses the ledger entirely, so a cancel and an expiry of the same listing can both return the item (finding 2).

## Proposed successor slices (none started; owner picks order)
1. **AH-SAFE-1 (small, highest value):** reject price 0 on sell; add `buyer_name IS NULL` to the cancel delete in a successor repository revision; reproduce finding 1 headlessly first.
2. **AH-EXP-1:** make expiry atomic and race-safe (transaction, `buyer_name IS NULL` and affected-row check on the delete, batch bound). Reproduce findings 2 and 3 on the disposable stack.
3. **AH-BUY-1:** design a durable purchase obligation (same five-state pattern); needs the owner decision on finding 5 first.
4. **AH-IDX-1:** indexes on `(seller, sale, id)` and a sargable expiry predicate; needs an owner-approved migration (existing-table change).
