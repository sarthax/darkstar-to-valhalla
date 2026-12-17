# Chocobo Racing: recurring NPC races (issue #87)

With `chocobo_racing_enabled: 1` the map server publishes a race field two slots ahead, runs each race at its
start time, holds the result until the finish, stores everything in MariaDB and recovers after a restart.
**Default off.** Players see announcements, tote boards, entrant lists and results (below). No betting, no spectator playback.

## Install

1. Back up the database.
2. Import `sql/slices/chocobo-racing/001_create_runtime_schema.sql` (adds four `circuit_*` InnoDB tables; safe to re-run).
   Also import `002_announcer_npcs.sql` (five hidden announcer NPCs; re-import it after any `npc_list.sql` reload from an older tree).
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

## What players see (Chocobo Circuit, zone 70)

- Zone calls shortly before and at each race start: "proceed to the grandstand", "the following race will be starting", with the race name and number.
- The five tote boards (events 333-337): countdown, paddock entrant details, the entrant list (packet 0x074) and the odds screen (0x073).
  Every pair shows **no bet**: no betting exists, so no pool is invented.
- `!chocorace`, `!chocorace entrants <race>`, `!chocorace results` (completed races only). This command also works outside the Circuit.
- Disabled or unavailable: the boards show "Preparations for the next race are underway", requests get no answer, the command says so.

Client ids were checked against the installed client's zone 70 files: dialog ids are LandSandBoat's minus 33
(`ROM4/1/15.DAT`), the board events are on their NPCs (`ROM4/0/75.DAT`), announcer ids and names match `ROM4/1/69.DAT`.
The signup and betting calls are left out until those features exist. LandSandBoat reference: `5f77448970`.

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
| `py -3.11 -B tools/tests/chocobo-racing-integration/test_circuit.py` | result gating, packet sizes and layout |
| `stack.sh up <racing.conf>` then `py -3 -B .../live_circuit.py <out>` | tote boards, packets, calls, command, disabled mode with a headless test client |

## Limits

- The repository test replaces the C++ query binding and signer with Python; the C++ ones are covered only by the real-server run.
- Commit failure with an unknown outcome is handled by re-reading on a later tick; it was tested as process death at commit edges, not as a lost COMMIT reply.
- Clean shutdown was not exercised (the test server is killed). No MariaDB failover or power-loss test.
- Internal race numbers, grades and timings come from the pinned LandSandBoat model (`0e8e276fd7`) and are not client ids.

## Betting (phase 3)

Import `003_betting.sql` too. Rules, odds, ticket format, states and recovery: [BETTING.md](BETTING.md). What upstream has for Chocobucks,
the grandstand and the pads, and why they are not ported: [PHASE3C-ASSESSMENT.md](PHASE3C-ASSESSMENT.md).
Test: `test_betting.py` (private database, real Lua modules, 63 checks) and `live_betting.py` (real servers and a test client).

## Release backlog

- [ ] Linux HMAC with identical persisted signatures (the codec uses Windows CNG)
- [ ] Linux/CMake build qualification
- [ ] Clean server shutdown
- [ ] Lost COMMIT acknowledgement
- [ ] Map-loop responsiveness while the racing database is failing (a tick can block about 3 s per attempt)
- [ ] Database failover
- [ ] Retail-client acceptance: announcements, boards, paddock, entrant list, odds screen (the headless client checks packets, not rendering)
- [ ] Base SQL files that fail to import into an empty database (unrelated to racing)
- [ ] Release build with redirected output fails its version-stamp step (`get_git_ver_win.bat` not found, exit 9009)
- [ ] Grandstand entrance, gates, teleport pads, grandstand pass key item, Chocobuck exchange (see PHASE3C-ASSESSMENT.md); signup calls
- [ ] Map-server crash between taking gil and recording the charge loses that purchase (BETTING.md)
- [ ] Wager and pool rows are not MAC-signed
- [ ] Retail text for refunds and payouts (chat lines are used)
