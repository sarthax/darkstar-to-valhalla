# AH-TXN-1A — managed SQL transaction foundation (issue #90)

## Status: R3 corrections complete, OFFLINE GO (x64 only)

**Update 2026-12-14:** runtime qualification against a disposable MariaDB 12.3.2
(Windows) passed 129/129 checks (`qualification/README.md`). Verdict there: scoped
GO for the managed foundation only; not integrated into any gameplay operation and
not tested on Valhalla's MariaDB 10.11.14 / Linux. This commit includes the owner's
`Sql_TryGetAutoCommit` getter patch exactly as qualified (owner authorized,
2026-12-14; patch also kept separately as `review-r3/01-user-getter.patch`).

**Priority:** Auction House is the primary development priority; Chocobo Raising
and Racing are deferred. Gameplay conversion of AH operations to this facility is a
separate, later, owner-authorized assignment.

Offline phase note: no live database was used for the R3 offline run. Nothing here is published or merged.

R3 changes on top of R2 (R2 receipt: `review/README-R2.md`, evidence: `review/`):

- R3-01: managed handles use `mysql_init(nullptr)`; init failure returns null;
  `mysql_close` frees it once. Unmanaged handles keep the embedded `MYSQL`.
- R3-02: identity is rechecked between the autocommit query and
  `START TRANSACTION`; a change quarantines with no transaction start.
- R3-03: fake driver models durability: failed-before-durable and
  durable-but-unacknowledged both return `Unknown`; no replay.
- R3-04: the probe server advertises multi-statements, with a positive control.

## Issue #90 scope addendum (record on the issue before publication)

- `tools/tests/sql_transaction_test.cpp`
- `tools/tests/sql_managed_wrapper_test.cpp`
- `tools/tests/sql_connector_probe.cpp`
- `tools/tests/sql_connector_probe.py`
- `tools/tests/run_sql_tests.bat`

## Contract

- Managed handles are opt-in (`Sql_MallocManaged`). Ordinary handles behave as before.
- One owner at a time. The capability (`SqlOwner`) is bound to the handle, the
  connection generation and a never-reused token.
- Acquire, Begin, statements, escaping, result access, result disposal, Commit,
  Rollback, Release (before Begin) and Discard all take the capability.
- Every legacy `Sql_*` call on a managed handle is refused before the driver,
  including Ping, Keepalive, SetEncoding, a second Connect and the legacy
  transaction/autocommit calls. `Sql_Free` is refused while the handle is owned.
- Begin requires the original server thread id and `@@autocommit` = 1. Anything
  else quarantines. Autocommit is never toggled.
- Any driver failure or identity change quarantines. There is no way out of
  quarantine: discard the handle and create a new one.
- Commit returns `Committed`, `NotAttempted` or `Unknown`. `Unknown` must be
  reconciled by the consumer. Nothing is retried or replayed.

## Connector verification

Linked client: `libmariadb64.dll`, client version 50500, SHA-256
`EC59D8EBDA7EA1D37EEC522E68CAE7CCA44183C219AA9E0D2289A8C161394D56`.
`mysql_get_option` is not exported, so the setting cannot be read back.

`tools/tests/sql_connector_probe.py` runs that DLL against a loopback fake
server that drops the socket, then issues queries or pings:

| `MYSQL_OPT_RECONNECT` | server connections seen |
|---|---|
| 1 (positive control) | 2 (reconnected) |
| 0 (wrapper setting) | 1 (no reconnect) |

The server advertised multi-statements; the client did not negotiate it with the
wrapper's flags (0), and did when asked to (positive control). The probe uses
connector-owned allocation and asserts the first query and both post-drop results.

**Header mismatch:** `win32/external/mysql/mysql.h` does not describe this DLL's
`MYSQL` layout (`handle.reconnect` read 0 with the option on, and 104 after
connect; measured by the R2 probe). The earlier draft wrote that field, which altered unrelated driver
state; the write is removed. Do not read or write `MYSQL` fields in DSP code.

Not covered: the 32-bit `libmariadb.dll`, any other DLL build, and behaviour
against a real server. A replaced DLL requires re-running the probe.

## Trusted-caller requirements

- One thread per handle. `SqlOwner` is a bearer value: whoever holds a copy is the owner.
- `Sql_t::handle` stays public; direct native calls bypass the boundary.
- Row pointers are invalid after the next managed call on the handle.
- After quarantine any holder of the pointer may `Sql_Free` it.
- Tables must be transactional (InnoDB). The wrapper does not check engines.
- Statements must start with SELECT, INSERT, UPDATE, DELETE or REPLACE. This is
  a leading-keyword allow-list, not a parser. Do not use stored functions or
  triggers with implicit commits, non-transactional engines, or external effects.
- A managed connection keeps the client's default character set and is not kept
  alive. An idle timeout surfaces as a failed Begin and quarantine. A consumer
  that needs a specific character set needs a new pre-acquire API.

## Tests and build

Run `tools\tests\run_sql_tests.bat`. Totals: `review-r3/test-results.txt`
(wrapper 1525 checks, 0 failures). Release x64 rebuild: 0 errors, 1062
warnings, one in the changed files (`sql.cpp` C4267, pre-existing line).
Hashes: `review-r3/build-receipt.txt` and `review-r3/source-hashes.txt`.

Shells that set `NoDefaultCurrentDirectoryInExePath` fail DSGame's post-build
`get_git_ver_win.bat` with exit 9009 after linking; unset it.

## Source identity

Base `ee83312b654ae59fa56c331daf9622c58969e2a8`, branch `codex/ah-txn-1a-foundation`.

`review-r3/01-user-getter.patch` is the pre-existing user change, byte-identical
to R2; `review-r3/02-managed-transaction.patch` applies on top of it. Do not
stage patch 01 without the owner's approval.

No gameplay callers, schema, runtime configuration or Chocobo files changed.
