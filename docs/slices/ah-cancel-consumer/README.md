# AH-TXN-1C: standalone direct-return consumer (issue #95) - offline candidate

**Status: OFFLINE and DISPOSABLE-RUNTIME GO for the contract below; gameplay HOLD.** Not wired into any handler, no inventory
mutation, no database was accessed, nothing is published. Predecessors are unchanged: the 1B repository
(`ah_cancel_repository.*`), the 1B draft schema (`sql/slices/ah-cancel-txn/ah_cancel_return.sql`), the managed
SQL wrapper and every existing gameplay file.

## Identities
- Offline candidate preserved: `c8432d318d96efb2008cb806898335ddd4c88dee` (tag `checkpoint/ah-cancel-consumer-c8432d31`).
  It lived on `codex/93-ah-cancel-txn` (local) under `ah-cancel-txn` paths and edited predecessor docs; this branch
  re-homes the same consumer sources into the paths issue #95 owns. The `.h`, `.cpp` and test blobs are byte-identical.
- Base: main `f1b568a47d21e45942e701f164b2566d379e20d5`, history-preserving merge of the exact published #94 head
  `e43b7649260b36ced3ea041d4e64a9cf027e4200` (includes #92 `148721c679`). The merge tree equals the #94 tree.
- Research commit `707998df9f9b9dfa36ffc422adebaf24eacb1fe6` is **not** an ancestor of this branch (read-only local
  reference, never to be published); its original worktree is untouched.

## Files owned by #95 and where they are
| Issue #95 ownership | This branch |
|---|---|
| `src/map/utils/ah_cancel_consumer.h/.cpp` | present |
| `tools/tests/ah-cancel-consumer/` | `ah_cancel_consumer_test.cpp`, `run_ah_cancel_consumer_tests.bat` |
| `sql/slices/ah-cancel-consumer/` | `ah_cancel_return_v2.sql` (supersedes the 1B draft only for combined testing; not applied) |
| `docs/slices/ah-cancel-consumer/` | this file |
Nothing outside those paths was added or changed on top of the #94 merge. The README and proposal edits made in
`c8432d31` under `docs/slices/ah-cancel-txn/` are not carried (predecessor documents stay frozen).

## Revised five-state contract
`ah_cancel_return.state` (InnoDB ledger only; no MyISAM statement is ever sent through the managed transaction):

| State | Meaning | Issue #95 draft numbering |
|---|---|---|
| 0 UNPAID | no grant attempted, no owner | 0 pending |
| 1 CLAIMED | one invocation owns it (`claim_token`); the adapter has **not** been called | part of 1 |
| 2 ATTEMPTING | attempt durably recorded **before** the adapter is called; a grant may have happened | part of 1 |
| 3 GRANTED | adapter confirmed the write and the ledger recorded it | 2 completed |
| 4 UNCERTAIN | outcome unknown; never regranted automatically; read-only in this slice | 3 quarantined |

Every transition is `UPDATE ... WHERE listing_id = ? AND state = ? [AND claim_token = ?]` with exactly one affected
row, in its own transaction on a dedicated managed handle, after in-session schema admission (InnoDB, primary key
exactly `listing_id`, required columns). `grant_slot` is diagnostic evidence only.

Flow of `deliver()`: admission + locked read + identity check + **claim 0->1** (one transaction) -> **attempt
record 1->2** (confirmed) -> `adapter.grant()` -> record `3` (Granted), release to `0` (NotGranted), or `4`
(Unknown). Unresolved COMMITs are settled by a fresh-session locking read, never by retry.

## Deviations from issue #95 and review-round corrections (R1)
The first candidate (69edd829) deviated from #95 in several places; R1 corrected these against the issue text:
- **Operator mutation removed.** `resolve()` is gone; state 4 is read-only through `inspect()` (issue: no operator mutation).
- **Unknown claim outcome never grants.** A lost claim acknowledgement returns `ClaimUnknown` even when a fresh read shows our own token; `recover()` releases the stale state 1 and a later `deliver()` grants once.
- **Injected precheck and evidence interface added.** `InventoryAdapter::precheck()` (item, quantity, free slot, Rare, authority; not a reservation, repeated inside `grant()`), `verify()` returning operation-specific `Evidence` (`Proven`, `ProvenAbsent`, `Unavailable`). Recovery of state 2: `Proven` -> 3, `ProvenAbsent` -> 0, otherwise quarantine 4. Slots, tuples and `grant_slot` are never evidence (tested).
- **Schema admission checks column types and nullability** (claim_token bigint unsigned NULL, grant_slot smallint unsigned NULL, claimed_at int unsigned NULL, state tinyint unsigned NOT NULL), after review finding that name-only checks admit tables on which releases fail forever.
- **Out-of-range diagnostic slot** is recorded as 0 so it cannot block recording a confirmed grant.
- **Pending record identity** is compared before answering from the in-process pending entry; a lost granted-record update re-reads the row.

Remaining deviations (reviewer decisions):
1. Five states instead of four (state 1 CLAIMED = adapter never called, state 2 ATTEMPTING = possibly granted). An aged state 1 is released to 0 by `recover()` rather than quarantined, because the attempt record is committed before any adapter call.
2. A durable attempt record whose acknowledgement was lost is confirmed by a fresh read before the adapter is called (state 2 with our own token); an unconfirmed one is not granted.
3. A confirmed-but-unrecorded grant is retained only in process memory (`pendingRecord`); after a restart the row is state 2 and is resolved only through adapter `verify()` evidence or quarantine. Durable retained evidence needs the production adapter's own operation receipt (the live harness models one in a synthetic MyISAM table).
4. `NotGranted` is the adapter's word that nothing was written and nothing can be written late.
5. Known low-severity review notes not changed: precheck and `verify()` run inside the row-locked transaction (a hung adapter holds the row lock; production adapter must not block), and two `Consumer` instances in one process must not own the same listing.

## Evidence
- Offline (fake driver and adapter, real consumer and managed wrapper): `run_ah_cancel_consumer_tests.bat` **217 checks, 0 failures**; scope scan clean. Seven consumer mutations each fail the suite (unknown claim permits grant 4, precheck ignored 15, Proven ignored 6, ProvenAbsent ignored 2, slot treated as evidence 8, grant without confirmed attempt 4, uncertain not blocking 13).
- Disposable runtime (**`ah_cancel_consumer_live.py`**, MariaDB 12.3 on 127.0.0.1:33917 behind a fault proxy on 33918, generated credentials, synthetic data, own datadir): **78 checks, 0 failures**. Scenarios R00-R10: admission refusals (MyISAM ledger, NOT NULL grant_slot, signed token), grant and repeat, precheck refusal and bag-full revalidation, lost claim acknowledgement, lost or dropped attempt record, lost granted-record acknowledgement, process death after write+receipt / between write and receipt / before write, two competing consumer processes, and proxy-log proof that the ledger connection never names `char_inventory`, `grant_receipt` or `delivery_box`. Cleanup verified (instance dir removed, both ports closed, no listeners). Sanitized receipts in `docs/slices/ah-cancel-consumer/receipts/`.
- Classification: offline model-plus-implementation tests and disposable runtime qualification only. The inventory adapter is a synthetic test adapter, **not** gameplay, and no live-server acceptance exists.

## Unresolvable interface requirement
A durable, operation-specific proof of a grant does not exist in MyISAM `char_inventory` (no origin identity). The production adapter must supply it (own receipt keyed by claim token, or equivalent) together with exclusive serialized inventory authority, revalidation before the effect, memory and client synchronization. Establishing that feasibility is the next roadmap item (production adapter authority contract); gameplay stays HOLD until then.
