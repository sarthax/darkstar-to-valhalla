# AH-TXN-1A-R3 runtime qualification (disposable MariaDB)

Authorized by the owner in chat (disposable MariaDB testing + ownership of the new test files). Reviewed R3 source was not modified.

## Identities
- Candidate: reviewed R3 sources, all 8 files match `review-r3/source-hashes.txt`; review zip SHA-256 `1cfb0b26bc29b1b63daf8334bfbb4cf21c8d1ab489d41572aeabc91571a00b7f`.
- Connector: `libmariadb64.dll` SHA-256 `ec59d8eb...161394d56` (matches reviewed connector), client version 50500, linked via `lib64\libmariadb64.lib`.
- Test binary: `tmp/ah-txn-1a/live_test.exe` = real `src/common/sql.cpp` + `taskmgr.cpp` + real client (no fake driver). SHA-256 `aa190517...3f1bf1`.
- Server: MariaDB 12.3.2 (Win64), `C:\Program Files\MariaDB 12.3\bin\mariadbd.exe`. **Not verified to equal the DSP deployment's server version.**

## Isolation (see `instance-receipt.txt`)
Own datadir (`tmp/ah-txn-1a-live/data`), port 33907, bind 127.0.0.1, `--no-defaults`, not a service, own database `ahq_synth` with two InnoDB tables, users `ahq` (DML only) and `ahq_obs` (SELECT only), generated password never recorded. The existing server on 3306 (mysqld) and `dspdb_fresh` were not contacted. Tests reach the instance through a loopback fault-injection proxy (33908). Harness setup/reset uses `ahq` via mysql.connector; durable outcomes are checked by an independent `ahq_obs` mysql.connector session, not by the code under test. Default instance `test` schema exists (MariaDB default), unused.

## Result
`py -3 tools/tests/sql_live_qual.py` via `tools/tests/run_sql_live.bat`: **129/129 checks pass**, run four times; the first two runs had test-authoring faults only (9, then 1 wrong expectation); the last two were clean. Full results, per-scenario before/after table snapshots, facts and the proxy statement log: `live-results.json`; server log `mariadb-server.log`.

| # | Requirement | Scenario | Result |
|---|---|---|---|
| 1 | connection/acquire/admission | s01 | pass |
| 2 | multi-statement txn, separate DML | s02 | pass |
| 3 | rollback, nothing durable | s03 | pass |
| 4 | independent observer isolation | s02, s03, s06, s14 | pass (uncommitted rows/updates invisible until commit) |
| 5 | unauthorized owner refused | s05 | pass (forged token, wrong generation, empty owner: query/commit/rollback/discard refused, real owner unaffected) |
| 6 | statement failure -> quarantine | s06 | pass (duplicate key; all later calls refused; nothing durable; no COMMIT sent) |
| 7 | connection loss in active txn | s07 | pass (proxy cut; handle quarantined; commit not reported Committed (NotAttempted); no INSERT/COMMIT sent after cut; no reconnect: only new connection is the post-free reconciliation read) |
| 8 | confirmed commit | s02 | pass (Committed, one COMMIT statement, durable) |
| 9 | commit failure before server execution | s09 | pass (proxy drops COMMIT unforwarded -> Unknown; observer + fresh connection: not durable; one COMMIT seen, never replayed) |
| 10 | durable commit, suppressed ack | s10 | pass (server executed, ack suppressed -> Unknown; observer: rows durable; one COMMIT, never replayed) |
| 11 | reconciliation | s09, s10 | pass (fresh connection, durable op identity `t_op.op_id` + `t_main.tag`: absent for s09, present for s10; same call distinguishes both) |
| 12 | stale capability | s12 | pass (released owner, completed owner: begin/query/commit/rollback refused) |
| 13 | autocommit preserved, unmanaged unchanged | s13, s02 | pass (`@@autocommit`=1 in txn and in a second txn; legacy handle autocommit write visible immediately; legacy call on managed handle refused) |
| extra | active-owner Discard | s14 | pass (server-side txn rolled back, lock released) |
| extra | allow-list / multi-statement | s05 | DROP/SET/DELETE-by-wrong-owner never reach the server; `SELECT 1; DELETE ...` DOES reach the server (leading keyword is SELECT) but the server rejected it (multi-statements not negotiated by the client): handle quarantined, table unchanged |

## Findings
1. **No defects found in the reviewed candidate.**
2. API semantics worth documenting (not defects): `Sql_ManagedDiscard` accepts only a current owner or an acquired-not-begun capability. After commit/rollback (Ready) or quarantine, the owner is invalidated, so the handle is freed with `Sql_Free`, which is permitted exactly when no owner is held (verified: `Sql_Free` on an active handle is refused and the handle stays usable). My first draft discarded with a stale owner (9 failing checks, all test-authoring faults); the corrected test uses `Sql_Free`. A consumer that wants to be sure a quarantined handle's server transaction is gone must free the handle: s06 shows the server transaction keeps its row lock until the handle is freed.
3. The multi-statement defence relies on the client not negotiating multi-statements (verified here live by the server rejecting the text, and earlier by the loopback probe). The statement text itself is not parsed beyond the leading keyword.

## Not qualified (stated, not guessed)
- Refusal of Begin when `@@autocommit` is 0: no way to produce that state through the public managed API without bypassing it; remains covered by the offline fake-driver tests only.
- `MYSQL_OPT_RECONNECT=0` on a real server: exercised indirectly (connection loss never resulted in a second connection; proxy log), plus the earlier loopback probe. No `mysql_get_option` is exported.
- Server crash/restart, long transactions, deadlock/lock-wait timeouts, concurrency among several managed handles, TLS, other MariaDB/MySQL versions, other fault boundaries (partial packet writes, loss during the BEGIN or during result fetch).
- Ack loss was injected at the TCP layer after the server replied, which is equivalent to a lost response, but it is one boundary, not all.

## Verdict
**GO** for autonomous Chocobo Racing persistence to *build on the managed transaction layer*, conditional on: each persistent operation carries a durable operation identity written in the same transaction (as `t_op.op_id` here) so an `Unknown` commit is reconciled from a fresh connection, never replayed; consumers free quarantined handles; and the unqualified items above are not relied on. **HOLD** on anything needing autocommit-off admission evidence, multi-handle concurrency or restart behaviour until separately tested.

## Closeout
- Expected use: one short-lived instance, <1 min of test runtime x4. Actual: instance ran about 5 minutes, datadir 155 MB, 4 test runs of about 5 s each.
- Started: one `mariadbd` (PID 35144, verified by path before stopping), stopped after the runs. Listening ports 33907/33908 are free (only TIME_WAIT sockets).
- Deleted: `tmp/ah-txn-1a-live/` entirely (data dir, `init.sql`, password file, pid files, server log copy kept here). Nothing else removed.
- Retained: this directory, `tmp/ah-txn-1a/live_test.exe` and `live_build.log`, all earlier R2/R3 evidence and zips (untouched).
- New files owned by this assignment: `tools/tests/sql_live_qual_test.cpp`, `sql_live_qual.py`, `run_sql_live.bat`, this directory. Nothing committed or pushed.
- Remaining cleanup owner: owner. `GIT_VER` (build artifact) and stray `sql_transaction_test.obj` in the worktree root remain untracked as before.
