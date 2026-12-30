# AH-TXN-1A — managed SQL transaction foundation (issue #90)

## Status: OFFLINE GO (x64 only), pending independent review

No live database was used. No commit, push or merge was made.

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

The login packet did not request multi-statements.

**Header mismatch:** `win32/external/mysql/mysql.h` does not describe this DLL's
`MYSQL` layout (`handle.reconnect` read 0 with the option on, and 104 after
connect). The earlier draft wrote that field, which altered unrelated driver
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

## Tests

Run `tools\tests\run_sql_tests.bat` (needs VS2019 and Python).

- `sql_managed_wrapper_test.cpp`: the real `sql.cpp` linked against fake
  `mysql_*` symbols; 1393 checks, 0 failures. Removing the managed guard in
  `Sql_QueryStr` produced 95 failures, so the harness detects a broken boundary.
- `sql_transaction_test.cpp`: state helper, pass.
- `sql_connector_probe.py`: pass (table above).
- `auction_display_test.cpp` (existing regression): exit 0.

## Build receipt

Release x64 full rebuild of `win32/darkstar.sln`, VS2019 14.29: 0 errors,
1062 warnings. One warning is in the changed files (`sql.cpp` C4267 on the
pre-existing `mysql_real_query` length argument).

| binary | SHA-256 |
|---|---|
| DSGame-server_64.exe | `0dcb54e2e5d2e9ce9f73cd821c811a0ec9ebc9b7a1787d58522ccd9697b91a0f` |
| DSConnect-server_64.exe | `b1d34dd9ea02a09856d722ee3bcc6b5d9d7ea8c7b206a8f066b521d69fb3cdee` |
| DSSearch-server_64.exe | `998e88455fa222175054378166b0d15a6cb039c86b6150ed1a913030a53517e8` |

Shells that set `NoDefaultCurrentDirectoryInExePath` fail DSGame's post-build
`get_git_ver_win.bat` with exit 9009 after linking; unset it.

## Source identity

Base `ee83312b654ae59fa56c331daf9622c58969e2a8`, branch `codex/ah-txn-1a-foundation`.

`review/01-user-getter.patch` is the pre-existing user change
(`Sql_TryGetAutoCommit`); `review/02-managed-transaction.patch` applies on top
of it. The one line the managed work adds inside that function (refusing managed
handles) is in patch 02. Do not stage patch 01 without the owner's approval.

No gameplay callers, schema, runtime configuration or Chocobo files changed.
