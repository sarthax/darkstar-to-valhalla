# Chocobo Racing: recurring NPC races (issue #87)

With `chocobo_racing_enabled: 1` the map server publishes a race field two slots ahead, runs each race at its
start time, holds the result until the finish, stores everything in MariaDB and recovers after a restart.
**Default off.** There is nothing for players to see yet: no packets, NPCs, announcements or betting.

## Install

1. Back up the database.
2. Import `sql/slices/chocobo-racing/001_create_runtime_schema.sql` (adds four `circuit_*` InnoDB tables; safe to re-run).
3. Build `DSGame-server` (Release x64; the codec uses Windows CNG, so this is Windows only).
4. Add to `conf/map_darkstar.conf`:

```
chocobo_racing_enabled: 1
chocobo_racing_integrity_key: <at least 32 random characters; keep it, do not reuse another password>
```

Optional timing, in seconds into each slot (defaults): `chocobo_racing_period` 900, `_registration_open` 23,
`_registration_close` 29, `_betting_close` 47, `_betting_close_notice` 53, `_start` 359, `_finish` 555.

Enable it on **one** map process only.

## Behaviour

| Situation | Result |
| --- | --- |
| Migration missing | Service stays off, server runs, error in the log |
| Different integrity key from the one first used | Service stays off, rows untouched |
| Database unreachable | Racing retries every 10 s; a tick blocks at most about 3 s per attempt |
| Restart or outage | A committed result completes unchanged; races whose start passed by more than 60 s are marked missed |
| A tampered row | That race is quarantined |

## Disable and rollback

Set `chocobo_racing_enabled: 0` and restart the map server: no racing queries are made and history is kept.
To remove the tables (a separate, deliberate step, after a backup): `circuit_race`, `circuit_clock`,
`circuit_configuration`, `circuit_schema_version`. Changing the key requires emptying `circuit_race` and `circuit_configuration`.

## Tests

| Command | Covers |
| --- | --- |
| `py -3.11 -B tools/tests/chocobo-racing-integration/test_service.py` | codec, config, disabled mode |
| `py -3.11 -B tools/tests/chocobo-racing-integration/test_repository.py` | the qualified persistence harness against the server's Lua repository (private MariaDB) |
| `py -3.11 -B tools/tests/chocobo-racing-integration/live_racing.py <DSGame.exe>` | real map server on a private MariaDB |

## Limits

- The repository test replaces the C++ query binding and signer with Python; the C++ ones are covered only by the real-server run.
- Commit failure with an unknown outcome is handled by re-reading on a later tick; it was tested as process death at commit edges, not as a lost COMMIT reply.
- Clean shutdown was not exercised (the test server is killed). No MariaDB failover or power-loss test.
- Internal race numbers, grades and timings come from the pinned LandSandBoat model (`0e8e276fd7`) and are not client ids.
