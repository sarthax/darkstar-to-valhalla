# Chocobo Racing DSP integration — local candidate

Issue #87 integrates the offline recurring racing foundation into a map-server
feature boundary. This candidate is **HOLD / not runtime-qualified**. The
feature configuration defaults off, and the C++ bridge deliberately refuses
activation because the production Lua repository callbacks are not implemented.
Do not enable it or apply the proposed SQL.

## Provenance

- Main baseline: `f1b568a47d21e45942e701f164b2566d379e20d5`.
- Exact SQLite/lifecycle predecessor: `bc7849b4193d46cc0e9cd1029246e449356c0e78`.
- Exact MariaDB qualification candidate commit: `bc7849b4193d46cc0e9cd1029246e449356c0e78`, parent `2df891eef890f14966b08426c892d019e27c641f`.
- MariaDB candidate bundle SHA-256: `ed3348583d01fd8fb1af236acd4c107485e3541c09e8be95dfca66439add1f7d`.
- Local issue branch starts at main and preserves that candidate with merge commit `813ade59ce`; first parent main, second parent predecessor.
- The MariaDB final qualification and cleanup receipts/logs are preserved under `../chocobo-racing-mariadb-1/`.
- Simulator and recurring engine retain upstream GPL attribution in their inherited README and file headers; pinned LSB reference is `0e8e276fd77cb84387d2706c7b8729290aa57edc`.

No new client/game IDs are introduced. Schedule, color, grade, weather and
simulator values are internal model values sourced from the pinned simulator
and LSB reference.

## Current code and limitation

The canonical `scripts/globals/chocobo_racing/` contains the reviewed simulator,
field, schedule and lifecycle copies, a bounded codec, validated config and a
service wrapper. `src/map/utils/chocoboracingutils.*` isolates the intended map
runtime seam; the main-thread task is registered only if initialization
succeeds. Startup checks an explicit schema marker and does not create tables.
Shutdown removes the task and closes racing state before Lua/SQL teardown.

The remaining blocker is material: the native racing repository is not
implemented. The service currently does not receive durable publish/load/claim/
commit/finish/due/watermark callbacks. Therefore the C++ initializer fails
closed and never registers its scheduler. No durable storage, read-only race
API, fencing, revision cache invalidation, restart recovery, or completed-result
readback is claimed for the integrated server. The proposed migration includes
the needed tables but has not been applied.

DSP's existing `Sql_TransactionStart/Commit/Rollback` helpers are fatal on SQL
errors. A future implementation must stay on a separate `Sql_t` session and
use that session's direct MySQL transaction APIs, including same-session
resolution of uncertain commit outcomes; never retry a transaction suffix on a
new connection. That adapter must be built and exercised against native
injectable SQL doubles before any separately authorized runtime admission.

## Offline proof

```powershell
py -3.11 -B tools/tests/chocobo-racing-integration/test_service.py
```

This covers Lua 5.1/LuaJIT codec round-trip, malformed payload rejection,
disabled no-clock/no-repository behavior and invalid schedule rejection. It is
not a production repository qualification. The inherited final MariaDB receipt
is standalone adapter evidence only, not evidence for this DSP runtime.

Release x64 map-server build: `win32/vcxproj/DSGame-server.vcxproj`,
`Configuration=Release`, `Platform=x64`. Candidate artifact and hash, exact
build command, warning summary, and remaining gates are recorded in
`INTEGRATION-RECEIPT.md`. The executable was not launched.

## Future admission and rollback

After separate reservation/approval: review the native repository and test
doubles; validate migration and rollback on an isolated authorized database;
confirm exact binary/schema identity; activate only one bounded field/result
campaign; verify restart and public completed readback; disable scheduling;
preserve rows and evidence. Do not run a live admission while AH-PAGINATION-
POC-1F owns the shared runtime reservation.
