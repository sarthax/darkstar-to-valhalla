# CHOCOBO-RACING-PERSISTENCE-1

This is an offline successor to `2df891eef890f14966b08426c892d019e27c641f`. It runs the recurring Lua scheduler and the qualified simulator through Python 3.11/Lupa and the standard-library SQLite driver. The proof uses worktree-local throwaway SQLite files only.

```powershell
py -3.11 -B tools/chocobo-racing-sim/recurring/persistence/qualify.py
py -3.11 -c "from lupa.luajit21 import LuaRuntime; LuaRuntime().globals().dofile('tools/chocobo-racing-sim/recurring/test.lua'); LuaRuntime().globals().dofile('tools/chocobo-racing-sim/test.lua')"
```

Use `--faults-only` to omit the two full-day campaigns. The harness supplies an isolated LuaJIT runtime (`unpack_returned_tuples=True`), `Repository.lua_adapter(lua)`, scenario clock and the standard race seed roots. No Lua or simulator files outside the recurring lifecycle were changed.

## Upstream and DSP reconciliation

Pinned LandSandBoat [`0e8e276fd77cb84387d2706c7b8729290aa57edc`](https://github.com/LandSandBoat/server/tree/0e8e276fd77cb84387d2706c7b8729290aa57edc), with inherited GPL provenance from the [recurring engine](../README.md):

| Source | Contract and actual limits |
|---|---|
| `sql/chocobo_race_results.sql` | One InnoDB row per `race_no INT UNSIGNED` primary key; no schedule namespace, secondary recovery index, claims, seeds, version or integrity tag. Full upstream race number is separate from its 18-bit display number. `chocobo_race_quills.sql` uses a separate FK and `(race_no,pair)` key; it does not strengthen race publication. |
| `src/map/lua/luautils.cpp` | `LoadChocoboRaceResult` selects one row by full number and decodes `places` as eight nibbles, packed participant and section structs, fixed 16-byte name buffers (save truncates to 15 bytes), weather, `run_at`, and two intro bytes. Missing tables are serialized as zero-filled fixed arrays. `SaveChocoboRaceResult` uses one `INSERT ... ON DUPLICATE KEY UPDATE` for the whole row: statement-level atomic row replacement, with no conditional state transition or protection against overwriting a prior publication or result. |
| `scripts/globals/hobbies/chocobo_racing/race.lua` | Cache of up to three races in a Lua VM, with the lowest full race number evicted first. A stored `run_at = 0` means posted; `run_at > 0` makes `runRace` return the saved result. `run_at` is sampled when simulation and intro generation have finished, rather than being a start claim. A restarted process can reload committed rows with the cache empty, but an interrupted process can neither authenticate nor reproduce the prior random draw. No cross-process cache invalidation or fenced claim is implemented there. |
| `announcements.lua` / `schedule.lua` | First tick posts current through N+2 and returns; normal ticks catch up only the last 60 seconds. Theatre/betting consumers use schedule time separately from database materialization. A restart does not provide a durable progress cursor or explicitly resolve interrupted simulations in these files. |

DSP already has `Sql_TransactionStart/Commit/Rollback` in `src/common/sql.{cpp,h}` and uses InnoDB for `auction_house.sql`; its checked-in `char_inventory.sql` uses MyISAM. A future racing transaction must use one connection and transactional tables throughout. The offline adapter keeps one race identity and the field/result separation from the recurring contract; it does not reuse packet-dependent storage or forward LSB’s overwrite behavior.

## Record, transactions and recovery

`repository.py` uses SQLite WAL, `synchronous=FULL` and `BEGIN IMMEDIATE` to serialize mutations. Identity is `(scheduleVersion, fullRaceNo)` with both a canonical key and a unique composite constraint. Display number/packed display ID, grade, color, schedule boundaries and configuration identity come from the original Lua descriptors. Record format 1 stores those descriptors plus the field seed, simulator seed/version, exact weather/racers and publication time. Progress adds state, unique claim token, first start and latest claim timestamps, lease deadline, committed result, commitment and completion timestamps. A canonical tagged-key JSON codec preserves Lua integer lane/section keys and numeric values. HMAC-SHA-256 with an externally supplied key authenticates the full record, including identity, field, result and state; a database key verifier rejects a wrong key. Indexed metadata is checked against the authenticated record when loaded. Corrupt rows are quarantined with original bytes retained. An incompatible database schema fails closed at open.

The lifecycle’s `load` seam now uses guarded publication, claim, commit and completion operations when a transactional repository is supplied; the memory path remains available. The repository’s `load` is privileged (it can retrieve a committed result before completion). The engine’s `getResult` is the public path and requires a verified completed record. SQLite primary-key uniqueness and a fresh random fence per claim protect logical commitment. Expired claims can be replaced only while the scheduled start is still eligible, after a five-second lease in the injected clock. Replay is limited to the existing 60-second lookback and always ends before the scheduled completion edge. The active schedule can reconcile at most 16 older outstanding rows per advancing tick using an index; the engine never simulates a historical backlog.

| Fault or change | Recovery policy |
|---|---|
| Before publication commits | SQLite rolls back. Replay or restore during the open betting window; no incomplete field can be observed. |
| After publication commits | Read the original snapshot. Replaying publication does not replace inputs. |
| During claim transaction | Uncommitted claim rolls back; the authorized edge can claim the same posted field. |
| After claim, before or during simulation | Wait for expiry and reclaim only inside the bounded start window, using the authenticated field, seed and matching simulator version. `interrupted` is the public status of expired, not yet terminal claims. |
| After simulation, before result commit | Apply the same retry rule. Physical computation may repeat; only one fenced result can commit. |
| After result commit, before completion | Do not simulate again. Keep result private; complete on the end edge or bounded overdue reconciliation. |
| After completion | Reopen the verified result; repeat or regressed ticks cannot rerun or unpublish it. |
| Corrupt or incompatible record | Quarantine without substituting a field or result. Fail closed on database/key/schema errors. |
| Simulator version unavailable | Mark pending race unavailable on attempted claim. A compatible committed payload can still be read without rerunning that simulator. |
| Schedule changes | Start a separate schedule namespace, watermark and identities; old rows are preserved and must be explicitly reconciled under their old schedule or voided by future policy. |
| Clock regression or jump | Durable observed/acknowledged decision timestamps reject regression even after an unacknowledged crash. The same unacknowledged second can replay. Consecutive ticks with no edge or recovery work advance only the in-process clock, so quiet seconds may be sampled again after restart without replaying a decision. Initial observations and jumps always use the durable cursor. An expired started race becomes `unavailable`; a posted race with no accepted start becomes `missed`. No fake results. |

Schedule event notifications remain transient; a crash can lose or replay them even though race records are fenced. The harness qualifies process termination with SQLite WAL on local storage, not power-loss durability, authenticated rollback of the entire database, protection against intentional deletion, key rotation, or concurrent scheduler leadership. There is one schedule driver per schedule version in this offline contract. Repository claims can contend across connections. Retained rows grow with races; no automatic pruning is implemented.

## Future betting admission and settlement

Admission would atomically check the circuit plus full race key/revision against the active validated schedule, verify the durably published snapshot, require an open `[bettingOpensAt, bettingClosesAt)` window and `posted` state, verify the exact simulator build/input availability, and bind any accepted ticket to that full key and field digest in the same transaction. Late publication at race start is ineligible. Use unpredictable seeds held server-side; the offline deterministic roots are unsuitable for betting.

Settlement requires verified, durably committed and publicly completed state bound to the ticket’s race and field revision. `missed`, `interrupted`, `unavailable` and `quarantined` do not mean a lost bet. A later design must define a resolution deadline, explicit void status, refund obligations and an idempotent ledger with one terminal outcome per ticket, including crash recovery across payout attempts.

## Production integration proposal

[`proposed-mariadb.sql`](proposed-mariadb.sql) is illustrative and unapplied. The proposal separates append-only published fields and committed outcomes from mutable lifecycle state. The state recovery index serves each circuit/schedule; histories and foreign keys use composite full identities. Unposted missed slots can remain implicit. Use separate privileges for field/result INSERT, lifecycle UPDATE and verified public reads. Preserve versioned serialized envelopes and store integrity key IDs; include the field digest and claim token in the signed result envelope. Verify both before exposing an outcome.

On one connection, publish field and state in the same transaction. An exact repeat returns the existing row; a content conflict rejects and alerts. For claim, lock the state row or use a revision compare-and-set, read authoritative database time, check version/inputs and update owner token, revision and lease. Simulate outside the transaction. On commitment, lock and recheck the fence and eligibility, insert the unique result, and update state in the same transaction; acknowledge only after commit. At or after the end edge, verify the result and conditionally complete. A worker whose lease has been superseded cannot write. Use a circuit scheduler lease or another explicit leader election for maps, and a durable outbox if notices require reliable delivery. Map caches may keep verified immutable payloads keyed by full identity and format, but cannot authorize execution, betting or settlement from a cached status. Invalidate mutable/public views by committed revision or read them afresh from the writer. Late/retired schedules must be drained or explicitly voided, with lookups remaining versioned.

Expand first with additive tables on an isolated staging server after separate approval; DDL transaction behavior, deployment privileges, indexes and failover settings require qualification. Keep the feature disabled through shadow verification and mixed-build checks; never run an old writer against the new tables. Enable read-only scheduling first. Roll back by disabling scheduling and admission, fencing outstanding workers, preserving rows and retaining a compatible reader for already committed results. Do not drop or rewrite data as part of rollback. Any future currency path must prove atomic/idempotent reservations and payouts on the deployed engines before betting is enabled.

**Recommended next assignment:** qualify the proposed claim and commit protocol against a separately authorized, isolated MariaDB instance with two workers, deadlock/failover cases and cache revision checks. Add an offline betting admission/void state model only after the storage protocol passes.

## Qualification and closeout

**OFFLINE PERSISTENCE GO.** Windows / Ryzen 5 5600X, Python 3.11, SQLite 3.45.1, Lupa 2.8 (LuaJIT 2.1.1774896198). All 18 memory-backed recurring tests and 11 unchanged simulator regression groups passed. The memory-backed 24-hour campaign took 2.89 seconds in the regression run. Lua 5.1 syntax, Python syntax and local Git scope/whitespace checks passed.

| 24-hour campaign | Uninterrupted | Six abrupt exits and restarts |
|---|---:|---:|
| Injected ticks / slots | 86,400 / 96 | 86,400 / 96 |
| Published fields | 98 | 98 |
| Completed / logically committed / public results | 96 / 96 / 96 | 96 / 96 / 96 |
| Physical simulator calls | 96 | 98 |
| Transient lifecycle events received | 866 | 863 |
| Unavailable or quarantined races | 0 | 0 |
| Finish-order and section-position digest | `674030142` | `674030142` |
| Database size after WAL checkpoint | 5,632,000 bytes | 5,632,000 bytes |
| Wall time | 22.930 s | 23.236 s |

All 98 lane-ordered snapshots matched across campaigns. The restart run killed the process immediately after publication (slot 8), after claim (17), inside the simulator’s running section (34), before the result committed (51), after the result committed (68), and before completion committed (85). It lost three transient notifications at post-commit exits; no committed state was lost. The two extra physical invocations were the in-simulation and pre-result-commit interruptions. Restart tests checked that a committed but unfinished result was private.

The standalone fault matrix passed nine child-process exits: before/after publication, before/after claim, inside simulation, before/after result commit, and before/after completion. It verified the surviving state before retry, clock-regression rejection at an unacknowledged boundary, original-field retention and result equality against the qualified simulator. Separate checks passed for competing SQLite claims, stale and duplicate commits, forged completion time, different field under the same key, display wrap, schedule changes, bad HMAC and authenticated incompatible record version, wrong integrity key, simulator version mismatch, bounded recovery of 40 seeded older races, and restart through quiet clock ticks.

Corrections during qualification: Lupa exposes a Python callable as userdata, so the harness wraps its injected clock in a Lua function. On that initial failure the SQLite file remained open during Windows cleanup; the harness now closes sessions even on failed assertions. The initial uninterrupted full-sync-on-every-tick run passed at 471.763 s, but its restart run was stopped in favor of persisting only decision ticks. The final campaigns above qualified this change with WAL `FULL` unchanged.

Resources expected and used: one isolated worktree, pinned-source reads, local SQLite and Lua/Python tests; no server, client, native playback, or connection to the DSP database. The original recurring worktree remains clean at `2df891eef890f14966b08426c892d019e27c641f`. Routine `.qualification-*` suites removed their own `*.sqlite`, `*.sqlite-wal` and `*.sqlite-shm` files. Manually removed the initial `.qualification-zzaius1a/publish_before_commit.sqlite` and the two stopped-run directories `.qualification-zyyfwh6o` and `.qualification-hv8wn76m`, containing only the fault-matrix, claims, identity, mismatch, bounded and baseline/restart SQLite fixtures and their WAL/shared-memory sidecars. Retain this receipt, the harness, and the local successor for review. The assignment owner controls future worktree retirement.
