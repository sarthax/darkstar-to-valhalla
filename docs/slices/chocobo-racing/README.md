# Chocobo Racing: recurring NPC races (issue #87)

> **Current state (2026-12-24):** this branch now includes betting, grandstand spectator playback (`chocobo_racing_spectator`, off by default) and the Circuit grounds ([CIRCUIT-GROUNDS.md](CIRCUIT-GROUNDS.md)). Checked in the retail client on a combined Auction House and racing build, including a winning payout. Not yet built or run on its own. Where the text below says playback, the grandstand, gates or pads are absent, or that retail acceptance has not happened, it describes earlier phases.

With `chocobo_racing_enabled: 1` the map server publishes a race field two slots ahead, runs each race at its
start time, holds the result until the finish, stores everything in MariaDB and recovers after a restart.
**Default off.** Players see announcements, tote boards, entrant lists and results (below). Betting is a separate v2 safety candidate held for qualification; no normal spectator playback on this branch.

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
  When betting is not admitted every pair shows **no bet**; admitted betting uses issued wagers.
- `!chocorace`, `!chocorace entrants <race>`, `!chocorace results` (completed races only). This command also works outside the Circuit.
- Disabled or unavailable: the boards show "Preparations for the next race are underway", requests get no answer, the command says so.

Client ids were checked against the installed client's zone 70 files: dialog ids are LandSandBoat's minus 33
(`ROM4/1/15.DAT`), the board events are on their NPCs (`ROM4/0/75.DAT`), announcer ids and names match `ROM4/1/69.DAT`.
Signup calls remain out of scope; betting calls require admitted betting. LandSandBoat reference: `5f77448970`.

## Disable and rollback

Set `chocobo_racing_enabled: 0` and restart the map server: no racing queries are made and history is kept.
Preserve race and wager history. Before any future removal or integrity-key change, stop wagering and reconcile all open liabilities, back up the database, and review a separate administrator-approved migration/rollback; never discard outstanding wager or race records.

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

Betting remains HOLD pending qualification of the [v2 safety candidate](BETTING-SAFETY.md). On a fresh disposable database import `003_betting.sql` too; old v1 markers are deliberately refused. Rules, odds and ticket format: [BETTING.md](BETTING.md). What upstream has for Chocobucks,
the grandstand and the pads, and why they are not ported: [PHASE3C-ASSESSMENT.md](PHASE3C-ASSESSMENT.md).
Test: `test_betting.py` (private database, real Lua modules, 63 checks) and `live_betting.py` (real servers and a test client).

Release candidate guide, operator recovery and the combined retail checklist: [RELEASE-CANDIDATE.md](RELEASE-CANDIDATE.md); evidence: [RELEASE-EVIDENCE.md](RELEASE-EVIDENCE.md).

## Release backlog

- [x] Linux HMAC: portable SHA-256 path, byte-identical to CNG on 168 vectors; Linux g++ probe qualified via `test_linux_hmac.py` (see LINUX-HMAC-PORTABILITY.md). Full map-server Linux link still HOLD.
- [ ] Linux/CMake build qualification
- [ ] Graceful (signal) server shutdown: not drivable headlessly here; abrupt-stop recovery qualified
- [ ] Lost COMMIT acknowledgement
- [ ] Map-loop responsiveness while the racing database is failing (a tick can block about 3 s per attempt)
- [ ] Database failover
- [ ] Retail-client acceptance: announcements, boards, paddock, entrant list, odds screen (the headless client checks packets, not rendering)
- [ ] Base SQL files that fail to import into an empty database (unrelated to racing)
- [ ] Release build with redirected output fails its version-stamp step (`get_git_ver_win.bat` not found, exit 9009)
- [ ] Grandstand entrance, gates, teleport pads, grandstand pass key item, Chocobuck exchange (see PHASE3C-ASSESSMENT.md); signup calls
- [x] v2 intent states, operator resolution and native trade snapshot qualified on Windows (see RELEASE-EVIDENCE.md); MyISAM host-failure durability remains limited. See BETTING-SAFETY.md.
- [ ] Wager and pool rows are not MAC-signed
- [ ] Retail text for refunds and payouts (chat lines are used)
