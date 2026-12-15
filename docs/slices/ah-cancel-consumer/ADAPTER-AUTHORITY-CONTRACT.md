# Production inventory adapter: feasibility and authority contract (AH-TXN-1C-R2)

Research only (source read, no code, no database, no server). Source: `charutils::AddItem` (src/map/utils/charutils.cpp:1182-1278),
`CItemContainer::InsertItem` (src/map/item_container.cpp:138-186), `zoneutils::GetChar`. Classification: static analysis, not tested.

## What the existing write path actually does
1. `AddItem(PChar, loc, id, qty, silence)` checks `GetFreeSlotsCount() == 0 || qty == 0` and a template lookup, then
2. currency items bypass slots (`UpdateItem`), Rare items are refused if `HasItem` in any container,
3. `InsertItem` claims the **first free in-memory slot** (slot 1..size), then `INSERT INTO char_inventory` (MyISAM, autocommit),
4. on SQL_ERROR it frees the in-memory slot and returns `ERROR_SLOTID` (255); success pushes `CInventoryItemPacket` + `CInventoryFinishPacket`.

Consequences for the adapter contract:
- The server memory container is the inventory authority; the table is a write-through mirror with no rows for slots the server considers free. Slot choice is therefore deterministic and never needs prediction; the adapter reads the slot `AddItem` returns.
- `ERROR_SLOTID` has four causes the return value alone cannot separate: full bag, Rare conflict, unknown template (all certain no-write, all detectable by precheck beforehand) and **SQL failure** (the INSERT may have been applied: lost acknowledgement). After a passing precheck on the main thread, `ERROR_SLOTID` can only be the SQL-failure case, so it must map to `Unknown`, never `NotGranted`.
- A `MyISAM` INSERT cannot be rolled back and is not inside the ledger transaction. There is no atomic join with the InnoDB ledger; the ledger state 2 record before the call (already implemented) is the only fence.
- `AddItem` merges nothing: stacks are always a new slot, so a grant of quantity N needs one free slot. A stack larger than the template's stack size must be split by the caller; the adapter must refuse (`QuantityInvalid`) rather than split silently.

## Authority requirements (all must hold; none is provided by the consumer)
| Requirement | Why | Feasibility |
|---|---|---|
| Character must be online and its `CCharEntity` resolved via `zoneutils::GetChar` | the in-memory container is authoritative; writing the table for an offline character is invisible to the next login only if no save rewrites it, which was not audited | feasible; offline sellers => `NoAuthority` precheck, retry later |
| Run on the map main loop thread only | `InsertItem` and `HasItem` are not synchronized; the message thread (`message::init`) must never call the adapter | feasible; enforce with a thread-id assert at entry |
| No other writer of the same container between precheck and effect | precheck is not a reservation | feasible on the main loop (single cooperative thread); the adapter repeats precheck inside `grant()` immediately before `AddItem` |
| Zone-change / logout in progress refuses (`NoAuthority`) | a character being saved or removed could lose the memory change | needs an audit of the char save path (not done) |
| Client synchronization | `AddItem` already pushes the inventory packets | provided by `AddItem`; adapter must not use a quiet path |

## Evidence contract (what `verify()` can honestly return)
- **Immediate path (no crash):** after `AddItem` returns a slot, the adapter may read `char_inventory` for exactly `(charid, location, slot)`; because the slot was free in memory and the table mirrors memory, a row there with the expected `itemId` and `quantity` is attributable to this call *only under the exclusive-authority invariant*. This justifies returning `Granted` after the write and is cheap, but it is not a durable operation receipt.
- **After a crash or restart:** there is **no durable operation proof**. `char_inventory` has no origin column; `signature` and `extra` carry item data and must not be overloaded. The ledger's recorded `grant_slot` is diagnostic and ambiguous after consumption or an identical item. Therefore the production adapter's `verify()` must return `Unavailable` (quarantine, state 4) unless a protected-file change adds a receipt. Overloading `extra` for non-usable items was considered and rejected: it changes persisted item data and can leak into trade, bazaar and delivery copies.
- Net effect: a crash between `AddItem`'s INSERT and the ledger's state-3 write strands one obligation in state 4 for owner review. It never double-grants. The window is a single UPDATE round trip; the tests already cover the quarantine path.

## Decisions required before gameplay integration (owner)
1. **Offline sellers:** accept "deferred until the seller is online" (consumer returns `PrecheckRefused/NoAuthority`) or require a different delivery path (delivery box with its own MyISAM loss windows, previously modelled and rejected). Recommendation: deferred direct return.
2. **Stranded state-4 handling:** accept owner review of quarantined rows (expected rare), or authorize a protected-file receipt change.
3. **Live acceptance:** requires a live or protected-environment server run; outside the current standing authorization.

## Proposed next slice (not started)
`src/map/utils/ah_cancel_inventory_adapter.{h,cpp}`: server-only implementation of `InventoryAdapter` (precheck: online, container free slot, Rare via `HasItem`, template exists, quantity within stack size, main-thread assert; grant: repeat precheck, `AddItem(silence=false)`, map `ERROR_SLOTID` to `Unknown`, success to `Granted(slot)`; `verify()` returns `Unavailable`). It needs a headless-server or fake-character harness to test; the character and item dependencies cannot be built in the existing link-time-fake test seam. The cheapest honest test is a headless run of the existing XiHeadless-DSP environment on a disposable database, which requires owner approval for live-server testing.

## Owner decisions (recorded in R2)
1. **Offline or unavailable seller: deferred direct return is accepted.** The obligation stays in the ledger (state 0) and is granted when the seller is online and prechecks pass. The listing is already off the AH at that point (the cancel commit deletes it atomically), so during the wait the item exists only as a ledger row owed to the seller. In normal operation the seller is online at cancel time and the grant is immediate, as today.
2. **No delivery-box fallback is built in this track.** The owner believes Valhalla already provides a delivery fallback for a full inventory. That is **not verified here**: this repository's current cancel path (`SmallPacket0x04E` case 0x0C) has no fallback. It rolls back and answers "inventory full" while the listing stays posted, and no repo document records a Valhalla fallback. Assumption to confirm against the Valhalla build before integration: if it exists, a bag-full precheck refusal may route to it; if not, the precheck refuses the cancel exactly like today, so no new behavior is needed.
3. **No owner-review procedure for stranded state-4 rows now.** Concern (kept, not mitigated): a crash inside the one-statement window between the inventory INSERT and the ledger's state-3 write leaves one obligation in state 4 that the code will never grant again. The item then sits in the seller's inventory or not, with no automatic way to tell. Expected to be extremely rare; the failure mode is a stuck item, never a duplicate. Revisit if it is ever observed, or if a protected-file receipt change becomes acceptable. No admin tooling, no mutation API.
4. **Live-server acceptance remains outside the standing authorization** and needs a separate owner approval.

## Next slice: safe cancellation integration plan (design only, not started)
Target the existing cancel case (`SmallPacket0x04E`, 0x0C) and nothing else:
1. Precheck as today: character online, free inventory slot, Rare duplicate; on refusal answer `0xE5` and leave the listing (current behavior, no ledger row).
2. `ah_cancel::Repository::cancel` atomically deletes the listing and inserts the ledger row (qualified 1B).
3. `ah_cancel::Consumer::deliver` immediately with the server-only adapter (`AddItem`, `ERROR_SLOTID` after a passing precheck maps to `Unknown`).
4. Granted: send the existing success packets. Anything else: send a neutral "being returned" outcome; a later login or periodic sweep calls `deliver` again for state 0 rows and `recover` for stale claims.
5. Leave the legacy delete-then-`AddItem` path intact behind a configuration switch until live acceptance, so rollback is a one-line setting.
Open before coding: the seller's online-or-zoning authority check (save path not audited) and the Valhalla delivery fallback question above.

## Implemented in R3 (offline qualified, NOT live-tested)
- `src/map/utils/ah_cancel_inventory_adapter.{h,cpp}`: server-only adapter bound to the packet-handling character on the main thread; precheck decision table (`evaluate`, 13 offline checks); `AddItem` failure after a passing precheck maps to `Unknown`; `verify()` stays `Unavailable`.
- `SmallPacket0x04E` case 0x0C: with map config `ah_cancel_ledger = 1` cancels run precheck -> repository `cancel` -> consumer `deliver`; the legacy path is untouched when the switch is 0 (default). `AuctionHistory_t` now carries `listingId` (history query selects `id`).
- AH history request (case 0x05) sweeps the seller's owed rows (state 0 delivered, stale state 1 released, stale state 2 quarantined), up to 24 per request, on the seller's own packet only.
- Results: `Returned`/`Pending` -> success packets, history entry erased and reloaded on the next request; `Refused` -> 0xE5 as before; `Unresolved` (unknown cancel commit) -> 0xE5 plus history reload; a repeated cancel of an already cancelled listing never reports a fresh return.
- Verification: full Release x64 server build and link succeeded in `tmp/` (not run); offline suites 217/0 and 13/0; independent agent review findings addressed (sweep window, stale history, repeat cancel, silence flag, unresolved mapping). **No runtime test of the handler exists**: it needs a server with a character, which needs owner approval for live or headless testing. Required before enabling: apply `ah_cancel_return_v2.sql` to a test database and set `ah_cancel_ledger=1` there only.
