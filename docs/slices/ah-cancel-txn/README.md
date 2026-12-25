# AH-TXN-1B: atomic cancellation return entitlement (isolated proof of concept, issue #93)

**Status: runtime-qualified isolated repository (scoped GO, see Disposition). Not wired into gameplay. Not published until the owner authorizes.**
Auction House is the primary development priority; Chocobo work is deferred.

## What this proves, and what it does not
Deleting one exact unsold InnoDB `auction_house` listing and recording a durable item-return
**obligation** can be one transaction with an explicit confirmed / unknown outcome that a fresh
session can resolve without replay. The obligation is **not** an inventory grant. Nothing here
grants an item, touches `char_inventory`, gil, `delivery_box`, packets or triggers, or claims
end-to-end exactly-once return. The existing cancellation handler is unchanged and does not call
this code.

## Baseline and delta
- Base: `main` `f1b568a47d21e45942e701f164b2566d379e20d5`.
- Dependency (history-preserving merge, exact): #92 head `148721c679b249aba719473ad87175ec57fabb33`
  (managed SQL foundation incl. the owner's `Sql_TryGetAutoCommit`). Inherited from #92, not new work:
  `src/common/sql.cpp`, `sql.h`, `sql_transaction.h`, `tools/tests/sql_*`, `docs/slices/ah-txn-1a/`.
- #91 (pagination, head `38ae7a5a8c1cfb55ea46345802e784b179ab2ad3`) was inspected read-only as the
  routing reference (writable and legacy action `0x0C`); it is not merged here and this slice does not
  depend on it.
- New work (only these paths): `src/map/utils/ah_cancel_repository.{h,cpp}`,
  `tools/tests/ah-cancel-txn/`, `sql/slices/ah-cancel-txn/ah_cancel_return.sql` (draft, not applied),
  this folder.

## Durable operation identity
One obligation per listing: `ah_cancel_return.listing_id` is the primary key (unique entitlement per
`auction_house.id`). The row stores the immutable snapshot `seller, itemid, stack, price, listed_at`
(the deleted row's `date`), `state` (0 = pending; later states belong to the future consumer) and
`created_at`. An existing entitlement is checked against `(seller, item, stack, price)`; a different
identity is refused (`IdentityConflict`). It does not rely on a MyISAM write, a `char_vars` flag or
process memory. Assumption: `auction_house.id` is not reused (InnoDB AUTO_INCREMENT persists across
restart on MariaDB 10.11); if an id were ever reused while an entitlement exists, the listing+entitlement
state is detected as inconsistent and refused, never "repaired".

## Repository behaviour (`ah_cancel::Repository`)
`cancel(Request)`: dedicated managed handle from a factory; `Acquire` + `Begin` (autocommit verified,
`START TRANSACTION`); **schema admission in the same session before anything is locked or written**
(both tables InnoDB, primary keys exactly `auction_house(id)` and `ah_cancel_return(listing_id)`, required
columns; failure returns `NoChange/SchemaNotAdmitted`); locking read of the entitlement then the listing (`FOR UPDATE`, fixed order);
validation (wrong seller, sold, stale item/stack/price, missing, existing entitlement); `INSERT` the
entitlement (affected rows must be 1); `DELETE` the exact listing (id, seller, unsold, tuple; affected
rows must be 1); `Commit`. Every path frees its handle before returning (`Discard` while owned, `Sql_Free`
once released or quarantined). No retry inside a call.

| Outcome | Meaning |
|---|---|
| `Committed` | confirmed commit (or proven durable by reconciliation) |
| `AlreadyCancelled` | identical entitlement exists, listing gone; nothing changed |
| `NoChange(reason)` | definitely nothing committed (refusal, failed statement, row-count mismatch, begin failure, or proven not committed) |
| `Unknown` | COMMIT outcome unresolved; the listing is blocked from retry in this process |
| `Inconsistent` | listing and entitlement both exist (or conflicting identity with both); listing quarantined in this process, no automatic repair |

**Unknown commit:** the quarantined handle is freed first (a closed connection cannot hold locks), then a
fresh verified session performs the same locking reads. Because the reads are `FOR UPDATE`, a session
whose old transaction is still in flight makes the read block; when it times out the result stays
`Unknown/ReconcileBlocked` and `cancel()` for that listing refuses with `PriorOutcomeUnresolved`.
Only when the locks are obtained is the state final: entitlement present + listing absent = `Committed`;
entitlement absent = proven not committed (`NoChange/NotCommitted`, a new explicit attempt is then
allowed). Absence read without the locks is never accepted as permission to retry. There is no
automatic replay anywhere: one INSERT and one DELETE per attempt, asserted by the tests.

**Concurrent purchase / cancel:** both serialize on the InnoDB row of `auction_house`. If a purchase
commits first, the cancel's locking read sees `sale != 0` and refuses (`Sold`); if the cancel holds the
row, the purchase's `UPDATE` waits and then finds no row. Qualified on a disposable MariaDB 12.3 instance (S02/S03/S05: the purchase blocks behind the cancelling
transaction and then affects 0 rows; a prior purchase makes cancel return `Sold`; concurrent duplicate
cancels give one `Committed` and one `AlreadyCancelled`). Valhalla's 10.11/Linux behaviour (including the wait time, which this API cannot set because
`SET` is not an allowed managed statement; the server's `innodb_lock_wait_timeout` applies) needs the
disposable-MariaDB qualification.

**Reconcile admission:** `reconcile()` runs the same schema admission in its fresh session before reading any
row; a failure returns `Unknown/SchemaNotAdmitted`, keeps (or establishes) the unresolved guard and never
clears it. Offline-qualified checkpoint before this change: tag `checkpoint/ah-cancel-txn-offline-4aef301e`
(`4aef301e95`, 225 checks).

**Unresolved guard identity (review R1 fixes):** the guard stores the original request identity
(listing, seller, item, stack, price). While it exists, `reconcile()` with any different identity is
refused (`Unknown/RequestMismatch`) before any database traffic and leaves the guard untouched; only the
original identity can resolve it.

**Restart and recreation:** the `unresolved`/`quarantined` sets are process-local and are lost when the
process ends. Within a process, and across repository recreation inside it, a `reconcile()` that cannot
reach a definitive answer (pending old session, lock timeout, no session, or failed schema admission)
re-establishes the unresolved guard under the original request identity, so `cancel()` keeps refusing.
This was exercised live (S08) with an orphaned server transaction released both as commit and as
rollback. A real process restart was NOT exercised: a caller that does not reconcile after a restart is
protected only by the database (the old transaction holds the locks, so a new `cancel()` blocks and then
fails with `StatementFailed`; that is a lock-wait outcome, not a guarantee). Consumers must reconcile every
listing they may have had in flight before cancelling after a restart. Bounded handling: each call opens
at most one transaction session (cancel adds one reconciliation session on `Unknown`).

**Schema admission:** enforced, not advisory. `cancel()` and `reconcile()` run the same read-only admission
in their own session before any locking read or write: both tables InnoDB, primary keys exactly
`auction_house(id)` and `ah_cancel_return(listing_id)`, required columns. A failure returns
`SchemaNotAdmitted` (cancel: `NoChange`; reconcile: `Unknown`, guard kept or established, never cleared).
`admitSchema()` exposes the same check. The additive table draft is
`sql/slices/ah-cancel-txn/ah_cancel_return.sql`; applying it is a separate owner-authorized step and its
disable plan never deletes data (see the file).

## Future consumer: moving an entitlement into MyISAM inventory (design only, not implemented)
The entitlement is the source of truth; inventory, gil and delivery writes are MyISAM, immediate and
non-transactional, and `AddItem` mutates memory and queues packets as it writes. A later consumer must:
1. Select pending rows for the logged-in character and claim one by compare-and-set on `state`
   (InnoDB, `UPDATE ... WHERE listing_id = ? AND state = 0`), recording a consumer claim id, committed
   BEFORE touching inventory.
2. Check capacity, Rare/Ex rules and item identity against the immutable snapshot (`itemid`, `stack`)
   before the claim is turned into a write; refuse without changing state if the grant cannot happen.
3. Perform the MyISAM `INSERT` into `char_inventory` once, then mark the claim done in InnoDB
   (`state` terminal). Memory and client packets are applied only after the DB write succeeds
   (the established DB-first ordering).
4. Make ambiguity explicit: a crash between steps 3 and the terminal mark leaves "claimed, grant
   unknown". The consumer must be able to prove whether the MyISAM row exists (needs a persistent item
   identity or a proven idempotent grant, which MyISAM `char_inventory` currently lacks) or quarantine
   the claim for operator review. Never auto-grant twice and never auto-compensate.
Crash windows and open constraints:
- claim committed, grant not started: safe, claim expires back to pending only by an explicit timed
  recovery with fencing against the original session.
- grant written, terminal mark lost: duplicate risk unless the grant is provably idempotent.
- grant written, memory/packets lost (restart): inventory is reloaded from the table, so the item
  appears; the client sees it at next load.
- inventory full / Rare conflict at claim time: obligation stays pending; UI/mail path undefined.
- no persistent item identity in `char_inventory`: the main unresolved constraint.
Optional alternative (not pursued): write the obligation as a `delivery_box` row for the seller. It
reuses an existing return path but adds a MyISAM write and a trigger (`delivery_box_insert`), so it
cannot join the InnoDB transaction and does not reduce complexity.

## Qualification
### Runtime (disposable MariaDB 12.3, synthetic fixtures)
Candidate `d458d08135` (product code; the head `00bdcf9be5` differs only in the runner): **99/99 checks, S00-S09**.
Sanitized receipt: `qualification/runtime-receipt.md`. Runner: `tools/tests/ah-cancel-txn/ah_cancel_live.py`
(plan-only unless `--execute-authorized`). Raw logs and machine identifiers are intentionally not in Git.

### Offline (fake driver)
`tools/tests/ah-cancel-txn/run_ah_cancel_tests.bat` (VS2019 x64): the real repository on the real managed
wrapper against a fake driver that models row locks, transactions, durable-vs-lost commits and
in-flight commits. 18 test groups, **244 checks, 0 failures** (149 original + 76 for the three review findings + 19 for reconcile admission); 0 compiler warnings in the new files;
scope scan: the repository files contain no gameplay, `AddItem`, packet, native-driver or
inventory/delivery/`char_vars` references. Mutation checks: original three (4, 2, 2 failures) plus admission removed from `cancel()` (20),
identity guard removed (13), failed reconcile not re-establishing the guard (5) and the `auction_house`
key check removed (6); the source was restored and re-verified each time.
Covered: commit; wrong seller; stale item/stack/price; sold; missing id; duplicate identical tuples;
repeat cancel; identity conflict; inconsistent quarantine; row-count mismatch (insert and delete);
failures at each statement; begin/connect/rollback failures; commit failed before durable; durable commit
with lost acknowledgement; commit in flight then settled either way; connection loss mid-transaction;
purchase/cancel ordering; no inventory/gil/delivery effects; schema admission positives and negatives;
handle/result cleanup.
Not done (by instruction): the #92 campaign was not repeated; no map build wiring, no Release x64 build.

## Limitations and disposition
- The offline fake models the repository's logic only; real InnoDB behaviour was qualified on MariaDB 12.3
  (Windows), not on Valhalla's MariaDB 10.11/Linux, and not through Valhalla's single shared
  auto-reconnecting connection.
- `Unknown` can stay unresolved indefinitely if the old session never settles; the operator must
  intervene. Process-local blocking is lost on a real restart (reconcile first; not exercised live).
- The obligation is unpaid until a consumer exists: wiring cancellation to this repository without that
  consumer would delete a listing and return nothing. **Do not enable.**
- Valhalla-specific behaviour (triggers, MyISAM engines, reconnect) is unverified against target source.

**GO (scoped):** the isolated repository is runtime-qualified on a disposable MariaDB 12.3 instance for atomic
delete+entitlement, purchase/cancel arbitration, repeated and concurrent cancel, connection loss before
commit, lost acknowledgement after a durable commit, fresh-session reconciliation, repository recreation,
and an unchanged MyISAM sentinel.
**HOLD** for gameplay: not wired; the entitlement has no consumer (see `INVENTORY-CONSUMER-PROPOSAL.md`);
Valhalla 10.11/Linux, the shared reconnecting connection and a real process restart are unqualified.
