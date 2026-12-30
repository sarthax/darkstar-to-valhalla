# AH-TXN-1C: consuming a cancellation entitlement (research and proposal, nothing implemented)

Scope: how to turn a durable `ah_cancel_return` row (AH-TXN-1B) into the player's item, using existing
mechanisms, with no engine conversion and no migration of existing tables. Source references are to this tree.

## 1. What the source does today

| Fact | Source |
|---|---|
| `char_inventory` is MyISAM, PK `(charid, location, slot)`; no column identifies where an item came from; `extra blob(24)` and `signature` carry item data | `sql/char_inventory.sql:20-31` |
| `AddItem` picks the first free slot **in memory** (`InsertItem` scans slots 1..size), then does a plain `INSERT INTO char_inventory`, then pushes `CInventoryItemPacket` + `CInventoryFinishPacket`. A failed INSERT frees the memory slot and returns `ERROR_SLOTID`. A duplicate slot is rejected by the PK | `charutils.cpp:1206-1275`, `item_container.cpp:138-159` |
| `AddItem` also refuses Rare duplicates (`HasItem`) and a full container, and currency is routed to `UpdateItem` | `charutils.cpp:1182-1215` |
| Inventory is loaded from the table at login (`LoadInventory`), so memory is rebuilt from the DB; there is no cross-session memory | `charutils.cpp:870-950` |
| Legacy cancel: `DELETE auction_house` then `AddItem` of `stack ? getStackSize() : 1`, inside `SetAutoCommit(false)`/`TransactionStart`; commit only if `AddItem` succeeded. `AddItem`'s MyISAM write is not undone by rollback, so a failed commit after a successful `AddItem` leaves the listing and the item (the #88 divergence). Listing carries no `extra`, so augment data was already lost at sell time | `packet_system.cpp:2440-2478` |
| The AH already has a durable, client-visible hand-off to a player: `delivery_box` box 1 ("inbox"). The `auction_house_buy` trigger inserts a gil row (`itemid 0xFFFF`, `itemsubid` = sold item, `quantity` = price, `sender 'AH-Jeuno'`, `senderid 0`) and `delivery_box_insert` assigns the slot (`>= 8`, `MAX(slot)+1`). PK `(charid, box, slot)` | `sql/triggers.sql:5-22`, `sql/delivery_box.sql:30-45` |
| Inbox is read from the DB each time the box is opened (slots `< 8`), queue rows (`>= 8`) are promoted into free slots by the existing handler, and "Take" does `DELETE` row + `AddItem` + commit, with the free-slot check, the Rare check and the client packets already implemented. "Drop" deletes the row | `packet_system.cpp:1611-1640, 1895-1960, 2077-2135` |
| A row with `senderid = 0` cannot be returned to a sender (Return path requires `senderid != 0`) | `packet_system.cpp:1992-2010` |
| Engine discrepancy to resolve at admission: the repo `delivery_box.sql` says InnoDB; the Valhalla developer response says `delivery_box` and `char_inventory` are MyISAM | `sql/delivery_box.sql:45`; Valhalla response 2026-12-14 |

## 2. Options compared

**A. Direct grant into `char_inventory` (call `AddItem`).** Rejected as the first consumer.
- Needs the character online (memory + packets) or a second offline-only writer for the same table.
- Exactly-once cannot be proven after a crash: the inventory row has no origin marker, so "granted?" can only be
  inferred from a slot that may have been legitimately reused (same item id and quantity). Marking `extra` or
  `signature` leaks a marker into live items.
- Slot choice is made from memory; the DB PK only catches collisions, it does not reserve slots.
- Memory/client sync is hand-made (packets pushed from the repository path), which is the coupling 1B avoided.

**B. Hand the entitlement to the existing inbox (`delivery_box`, box 1) and let the existing Take flow do the
inventory write. Recommended.** It reuses the slot assignment trigger, queue promotion, the Rare/full-bag checks,
client packets and memory/DB reload that already exist; it needs no new inventory-writing code; it works for
online and offline players (the box is read from the DB when opened).

## 3. Recommended mechanism (B)

Addition of one column pair is NOT required; the entitlement table already has `state`. Proposed states:
`0` unpaid, `1` delivering (intent recorded), `2` delivered to inbox. `3` quarantined for operator review.
Identity of the item = `itemid`, quantity = `stack ? getStackSize() : 1` (identical to legacy cancel), `extra`
empty (the listing never stored it). Sender text `AH-Jeuno`-style with `senderid 0`.

### 3a. delivery_box is InnoDB (as the repo SQL file says)
One transaction on the same connection: `SELECT ... FOR UPDATE` the entitlement (state 0) -> `INSERT INTO
delivery_box (...)` (trigger assigns the slot) -> `UPDATE ah_cancel_return SET state = 2 WHERE listing_id = ?
AND state = 0` (affected must be 1) -> COMMIT. Atomic; crash or `Unknown` is resolved by the same fresh-session
reconcile pattern as 1B (state 2 + row exists, or state 0 + no row). No ambiguity.

### 3b. delivery_box is MyISAM (what Valhalla reported)
The INSERT is immediate and cannot join a transaction, so use an intent record:
1. TXN1 (InnoDB): lock entitlement, `UPDATE state = 1 WHERE state = 0` (affected 1), COMMIT. Intent is durable
   before any MyISAM write.
2. One autocommit `INSERT INTO delivery_box`. Marker so the row can be found again: `sender` = `AHC` + listing id
   (<= 15 chars; displayed as the sender name, so choose the final wording with the owner) and `senderid 0`.
3. TXN2 (InnoDB): `UPDATE state = 2 WHERE state = 1` (affected 1), COMMIT.
Crash recovery, run per entitlement before any consumer retry:
- state 1 and exactly one marked row exists -> finish step 3 (mark 2). Never insert again.
- state 1 and no marked row -> **ambiguous** (never inserted, or inserted and already taken/dropped by the
  player). Do not insert; set state 3 and report to the operator. This is the same "never guess" rule as 1B
  `Unknown`. The window is: crash/connection loss between step 1 and step 2, or a failed step 3 followed by the
  player taking the item. It is kept small by running steps 2 and 3 in the same call with no yield.
- state 1 and more than one marked row -> state 3 (duplicate), operator.
To make state 1 always decidable without operator action, a later, separately authorized change can add one
hook in the existing Take (`0x0A`) and Drop (`0x0B`) paths that sets `state = 3`-equivalent "consumed" for rows
carrying the marker. That touches `packet_system.cpp` (outside the 1B ownership) and is not required for a safe
first version because the ambiguous case fails closed (no duplicate, possible operator-resolved loss).

### 3c. Duplicate prevention, summarized
- Exactly one consumer attempt per listing: the `WHERE state = 0` / `state = 1` compare-and-set with affected
  row count 1 (same technique as the 1B INSERT/DELETE counts).
- Marker + PK `(charid, box, slot)` stop a second insert from silently overwriting; the trigger's `MAX(slot)+1`
  race on a MyISAM table can only fail the INSERT (PK), never replace a row, so the retry rule is "re-read the
  marker first".
- Inbox row is consumed by the existing Take (`DELETE` + `AddItem` + commit). That path has the #88 window when
  `delivery_box` is MyISAM; this proposal does not add to it and does not hide it.

### 3d. Slot reuse, memory and client synchronization
- No inventory slot is chosen or reserved by the consumer, so slot reuse cannot corrupt anything; the existing
  `AddItem` picks the slot at Take time from live memory.
- Inbox slots are assigned by `delivery_box_insert`; queue promotion and compaction are existing code.
- Memory/client: nothing is pushed by the consumer. The client sees the row the next time it opens the inbox
  (`packet_system.cpp:1611`), and the Take path pushes the inventory packets. An optional "you have new mail"
  nudge is a UI convenience, not a correctness need, and is out of scope.
- Full bag: Take already answers `0xB9` and leaves the row. Rare duplicate: `AddItem` returns an error and the
  existing path reports it. Both leave the row in the inbox, i.e. the obligation stays visible, not lost.

## 4. Smallest implementation slice (for owner approval, not started)
1. `ah_cancel_consumer.{h,cpp}` next to the 1B repository, same managed-SQL session pattern, a `deliver(listingId)`
   and a `recover(listingId)` that follow 3a/3b, with engine detection in admission (`information_schema.tables`
   engine of `delivery_box`; refuse an engine that is neither expected).
2. Extend the draft SQL minimally: allow `state` values 0-3 (the column already exists; no schema change).
3. Fake-driver tests first (crash at every step, duplicate, ambiguous), then one disposable-MariaDB run with a
   synthetic MyISAM `delivery_box` and the real `delivery_box_insert` trigger (the trigger must be installed in the
   fixture; 1B's fixture did not include it).
4. Only after both: a separate, owner-approved wiring change (the `packet_system.cpp` cancel case calls
   `cancel` then `deliver`), and the optional Take/Drop hook.

## 5. Open questions for the owner
- Confirm `delivery_box` engine on Valhalla (repo file says InnoDB, the response says MyISAM): decides 3a vs 3b.
- Sender text shown to the player for a returned listing.
- Whether the ambiguous state-3 outcome (operator review) is acceptable, or the Take/Drop hook is worth the
  protected-file change.
- Inbox capacity limits for a player with many cancellations (queue rows are unbounded by this code).

Not verified here: behaviour on MariaDB 10.11/Linux, and the live engines of Valhalla's tables.
