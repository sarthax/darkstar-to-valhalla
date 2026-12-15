# AH-TXN-1C: standalone direct-return consumer (issue #95) - offline candidate

**Status: OFFLINE GO for the contract below, gameplay HOLD.** Not wired into any handler, no inventory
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
| 4 UNCERTAIN | outcome unknown; never regranted automatically | 3 quarantined |

Every transition is `UPDATE ... WHERE listing_id = ? AND state = ? [AND claim_token = ?]` with exactly one affected
row, in its own transaction on a dedicated managed handle, after in-session schema admission (InnoDB, primary key
exactly `listing_id`, required columns). `grant_slot` is diagnostic evidence only.

Flow of `deliver()`: admission + locked read + identity check + **claim 0->1** (one transaction) -> **attempt
record 1->2** (confirmed) -> `adapter.grant()` -> record `3` (Granted), release to `0` (NotGranted), or `4`
(Unknown). Unresolved COMMITs are settled by a fresh-session locking read, never by retry.

## Deviations from issue #95 (reviewer decisions)
1. **Five states instead of four.** Splitting the issue's state 1 into CLAIMED (no adapter call yet) and ATTEMPTING
   makes pre-grant crashes definitive, so they need no quarantine. The issue's "possibly granted" is state 2.
2. **Recovery releases an aged state 1 to 0** (`recover()`), instead of quarantining it. Justified because the attempt
   record is committed before any adapter call, so state 1 proves no grant was attempted; it is never granted from a
   recovered state. State 2 (the issue's state 1) is quarantined (state 4), never completed or regranted.
3. **A claim whose COMMIT acknowledgement was lost may proceed** when a fresh locking read proves state 1 with this
   invocation's own token (tested: lost claim acknowledgement still grants once). The issue text says an unknown claim
   outcome blocks the grant. If the stricter rule is wanted, return `ClaimUnknown` instead; one-line change, not made
   here because the candidate is preserved.
4. **Operator resolution is implemented** (`resolve()` with the claim token from `inspect()`). The issue says no
   operator mutation implementation. This is scope beyond the issue; it is isolated and removable.
5. **No injected precheck/evidence interface.** The adapter has only `grant()`. Template, quantity, free slot, Rare
   and session-authority prechecks, revalidation immediately before the effect, and evidence reporting are adapter
   responsibilities that this slice does not define or test beyond "adapter reports NotGranted". Criterion 2 is
   therefore only partially met. The consumer does **not** predict the slot (it stores what the adapter reports).
6. **No durable retained evidence for a confirmed-but-unrecorded grant.** It is held in process memory and retried
   (`pendingRecord`); after a restart the row is state 2 and becomes uncertain, so it needs an operator. The issue
   asks for conditional completion retries with retained evidence; that needs a durable, operation-specific proof
   that the unresolved interface (below) must supply.
7. **`NotGranted` trusts the adapter.** The consumer releases to pending when the adapter says "certain no write".
   Positive proof that no late write can occur is the adapter contract (header comment), not something the consumer
   can verify.

## Evidence (offline, fake driver + fake inventory adapter; real consumer and real managed wrapper)
`run_ah_cancel_consumer_tests.bat`: **160 checks, 0 failures**, 10 test groups, 0 compiler warnings in the new files,
scope scan clean (no `AddItem`, `charutils`, packets, native driver, inventory/delivery tables). Highlights
(function -> topic):
- **Stale-claim recovery** (`testCrashWindows`, `testLostAcknowledgements`, `testCompetingConsumers`): death before the
  attempt record leaves state 1; `recover()` releases it and exactly one later grant happens; a stalled consumer's
  attempt CAS fails after another consumer released its claim; a pending claim commit that settles later is respected
  (`Busy`) until `recover()`; the age gate (`TooYoung`) protects a possibly live consumer.
- **Competing consumers** (`testCompetingConsumers`): a second consumer during a live grant gets `Busy`; a lost claim
  race (state moved between read and UPDATE) is `ClaimLost` with the adapter never called; recovery marking an
  in-flight attempt uncertain makes the original consumer report `GrantedUnrecorded` and not overwrite state 4;
  independent listings do not interfere.
- **Unresolved grant attempts** (`testUncertainNeverRegrants`, `testSlotReuseIsNotProof`, `testCrashWindows`): Unknown
  (with or without a write), death before/after the write, death before the granted record, and a failed uncertain
  record write (state stays 2, recovery marks 4) never regrant; slot emptied, or refilled with an identical item,
  never changes the outcome; the adapter was called exactly once in every ambiguous case.
- **Operator-resolution boundaries** (`testUncertainNeverRegrants`, `testDefinitiveNoWriteIsRetryable`): `resolve()`
  works only on state 4, only with the exact claim token (`TokenMismatch`, `NotUncertain` otherwise), cannot be
  applied twice, `ConfirmedNotGranted` is the only way back to 0 from uncertain, `ConfirmedGranted` is the only way to
  3; failed schema admission refuses `deliver`, `recover` and `resolve` before any write.
- Lost acknowledgements at the claim, attempt and granted-record commits are each tested for durable, non-durable and
  in-flight outcomes; state at the moment of the adapter call is asserted to be 2 with the invocation's token.

Mutation checks (consumer restored byte-identical after each; final run 160/0): grant without a confirmed attempt
record 4 failures; recovery not marking state 2 uncertain 26; admission removed from `deliver` 16; unknown record
commit not reconciled 1; uncertain state not blocking 9. The 1B suite (244/0) and the delivery model (18/0) are
unchanged and were not repeated for this package.

## Unresolvable interface requirement
A **durable, operation-specific proof of a grant** does not exist in the MyISAM inventory: a `char_inventory` row has no
origin identity, and an inferred match from `(item, quantity, slot)` is explicitly not proof. Without the production
adapter exposing such evidence (or a protected-file change that writes one), a confirmed grant whose ledger record is
lost can only end in operator review. This slice does not invent that proof.

## Operator review and future integration requirements
- State 4 rows are stranded obligations until an operator inspects the character's inventory and calls `resolve()`
  with the token from `inspect()`. This is **not** automatic exactly-once recovery.
- Before gameplay wiring: exclusive serialized character inventory authority, precheck plus revalidation immediately
  before the effect, verification of the actual slot chosen (not prediction), memory and client synchronization,
  restart and receipt semantics, a production adapter, qualification on a disposable MariaDB with a MyISAM inventory
  sentinel, and owner approval to apply the v2 schema. None of these exist in this slice.
