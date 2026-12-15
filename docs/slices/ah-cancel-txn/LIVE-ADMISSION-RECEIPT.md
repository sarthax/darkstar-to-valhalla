# AH-TXN-1B live runtime qualification: admission receipt (PREPARED, NOT STARTED)

Status: **historical pre-run admission record.** The campaign was later authorized and executed; results are in `qualification/runtime-receipt.md`.

## Identities
- Offline-qualified checkpoint: tag `checkpoint/ah-cancel-txn-offline-4aef301e` = `4aef301e9535178feb61ee5fa00bee8ffb8a0295` (225 checks).
- Candidate with reconcile admission: the commit containing this file's parent; offline suite 244 checks, 0 failures,
  mutation "reconcile admission removed" fails 3 checks, source restored and compared.
- Foundation: #92 head `148721c679b249aba719473ad87175ec57fabb33` (tree unchanged). 1A campaign NOT repeated.

## Reused 1A infrastructure
Same approach as `tools/tests/sql_live_qual.py`: private instance, loopback fault proxy, independent read-only
observer, proxy statement log, cleanup receipt, real `sql.cpp` on the real x64 MariaDB client. The proxy is a trimmed
copy (1A script is not importable) with added modes: `cut_on <stmt>`, `drop_before` COMMIT, `lost_ack`,
`hold_commit`, `orphan_commit` (server transaction left open, released as commit or rollback).

## Files (all in the six-file ownership scope)
- `tools/tests/ah-cancel-txn/ah_cancel_live_test.cpp` live client (compiled, 0 warnings in owned files; one dry
  invocation against a refused loopback port returned `no transactional session`, no database involved)
- `tools/tests/ah-cancel-txn/ah_cancel_live.py` runner; **default is plan-only**; the campaign needs `--execute-authorized`
- `tools/tests/ah-cancel-txn/run_ah_cancel_live.bat` `build` | `plan` | `run <out> --execute-authorized`

## Admission gate (all must hold before start)
| Gate | Plan |
|---|---|
| Existing database | none touched; no `dspdb*`, no map.conf credentials read |
| Instance | new datadir `tmp\ah-cancel-live` (refuses reuse), 127.0.0.1:33917, proxy :33918, `--no-defaults`, `innodb_lock_wait_timeout=4` |
| Credentials | generated per run, restricted users (`ahq` DML on two synthetic DBs, `ahq_obs` SELECT), never written to evidence |
| Data | synthetic: InnoDB `auction_house` + draft `ah_cancel_return` (from the sql slice), MyISAM `char_inventory`/`delivery_box` sentinels; second DB with MyISAM `auction_house` for the refusal case |
| Binary | `C:\Program Files\MariaDB 12.3\bin` (server 12.x; Valhalla runs 10.11, a stated unqualified boundary) |
| Cleanup | server terminated by its own pid, datadir removed, both ports verified closed, receipt in `live-results.json` |
| Out of scope | gameplay, inventory grants, return consumer, Valhalla version/Linux, multi-process map server, publication, merge |

## Scenarios (S00-S09) and expected facts
See `python ah_cancel_live.py x y` output. Each asserts observer-visible state, proxy statement counts (no replay,
one INSERT/DELETE/COMMIT), and unchanged MyISAM sentinel checksums/rows with no statement naming those tables.

## Not run / risks
Nothing executed yet, so no result is claimed. Runner logic is unexecuted code: a first run may expose harness
defects, which would be reported as harness defects, not product results; at most one correction pass is planned.

## Authorization requested
Start the disposable campaign described above (one instance, one run, then cleanup).
