# Chocobo Racing release candidate RACING-FINAL-1 (issue #87)

**Status: awaiting owner retail-client acceptance. Nothing here is merged, deployed or activated.** Everything is
default off. Chocobo Racing is independent of the Auction House and Chocobo Raising changes: it needs none of their
tables, code or settings.

## What is included

| Piece | PR | Default |
| --- | --- | --- |
| Recurring NPC races: schedule, field, simulator, signed InnoDB persistence, restart/missed-race recovery | #107 | off (`chocobo_racing_enabled`) |
| Announcements, tote boards, entrant lists, results (`!chocorace`) | #108 | on with racing |
| One-shot retail playback probe (event 210) | #109 | off (environment variables, see PLAYBACK-ACCEPTANCE.md) |
| Betting counters, quinella tickets, odds, payouts | #110 | closed unless `circuit_wager` v2 is installed |
| Betting safety: durable intent before every inventory/gil mutation, exact ticket/trade validation | #113 | part of betting |
| Race-bound grandstand spectator playback | #114 | off (`chocobo_racing_spectator`) |
| Portable HMAC, tick timing, operator resolution, release documentation | final PR | - |

Not included (deferred backlog): Chocobuck exchange, grandstand entrance/gate events, teleport pads, player-owned
racing registration/progression, guild-shop chick owner events, general inventory modernisation.

## Installation (disposable or staging server first)

1. Stop the map server. Back up the database.
2. Import in this order (each is additive and safe to re-run):
   1. `sql/slices/chocobo-racing/001_create_runtime_schema.sql` — four `circuit_*` InnoDB tables, schema marker `chocobo-racing`.
   2. `sql/slices/chocobo-racing/002_announcer_npcs.sql` — hidden announcer NPCs (re-import after any `npc_list.sql` reload).
   3. `sql/slices/chocobo-racing/003_betting.sql` — `circuit_wager`, `circuit_wager_audit`, marker `chocobo-betting` = 2.
   Skip 003 for a racing-only install; the counters then stay closed and the log says so.
3. Build `DSGame-server` (Windows Release x64 qualified; Linux notes below). Redirected-output builds report
   `get_git_ver_win.bat` exit 9009 at the version-stamp step; the executable is still produced.
4. Add to `conf/map_darkstar.conf`, on **one** map process only:

```
chocobo_racing_enabled: 1
chocobo_racing_integrity_key: <32+ random characters; store it; changing it later disables racing>
# optional, default off until retail qualification of playback:
chocobo_racing_spectator: 1
```

Timing keys (seconds into each slot; defaults): `chocobo_racing_period` 900, `_registration_open` 23,
`_registration_close` 29, `_betting_close` 47, `_betting_close_notice` 53, `_start` 359, `_finish` 555;
`_epoch_offset`, `_field_seed`, `_simulator_seed` change published history — do not alter them on a live schedule.

## Admission rules (what keeps it off)

- No migration, wrong schema marker, unreachable database or wrong integrity key: racing stays off, the server runs, the log says why.
- Betting needs racing on, `circuit_wager` as InnoDB, marker `chocobo-betting` = 2 and `circuit_wager_audit`. A v1 marker (earlier unreleased candidate) is refused and never converted.
- `chocobo_racing_spectator` has no effect unless racing is on; with it off the Lua binding does not exist.

## Disable and roll back

- **Disable:** set `chocobo_racing_enabled: 0`, restart. No racing queries run; tables and history are kept. Players holding tickets keep them; they cannot be redeemed until racing is re-enabled.
- **Spectator only:** `chocobo_racing_spectator: 0`, restart.
- **Before removing anything:** stop the map server, run `!chocorace unresolved` (or the SQL below) and settle every open wager; back up the database. Never drop `circuit_*` tables while wagers are `issued` or uncertain — tickets are the players' property.
- Binary rollback: the previous server build ignores the new settings and tables.

## Operator recovery (uncertain states)

A crash or lost acknowledgement during a gil/ticket change leaves a wager in an `*_try` state. The server never retries
or refunds these by itself (except a confirmed charge with no ticket attempt, after 60 s). List them:

```
!chocorace unresolved            (GM level 4+)
SELECT serial,race_no,pair,quills,cost,buyer,state FROM circuit_wager
 WHERE state IN ('charge_try','issue_try','void_try','paywin_try','payref_try','dispose_try') ORDER BY serial;
```

Check the character's gil, inventory (chocobet ticket 2479 with that serial in its extra data) and economic records,
then state what actually happened:

```
!chocorace resolve <serial> <new state> <note of 10+ characters naming the evidence>
```

| Row is | You verified | New state |
| --- | --- | --- |
| charge_try | no debit happened / debit happened | void / charged |
| issue_try | ticket exists / does not exist | issued / charged |
| void_try | refund received / not received | void / charged |
| paywin_try | winnings credited / not | paid / issued |
| payref_try | refund credited / not | refunded / issued |
| dispose_try | ticket gone / still there | disposed / issued |

Each attempt is appended to `circuit_wager_audit` (operator, previous and new state, note, time) before the guarded
change; a stale or impossible request changes nothing. `charged` rows are then refundable by the player with `!chocorace recover`.

## Known limitations and residual risks

- Retail rendering of every screen, the playback frames and the odds/ticket menus is **not verified**; the headless client checks packets only.
- The spectator names packet (0x5D) is widened to 0x68 bytes so all four entrant names per half are sent; the legacy 0x58-byte size cut the fourth name off. The length is **not retail-verified**: confirm all eight names show (checklist step 7). Revert risk: shipping the legacy size would show three names per half.
- A crash between the native gil debit and the `charge_try`→`charged` write is held for an operator, not auto-corrected; wager rows are not MAC-signed; MyISAM gameplay tables give no power-loss guarantee.
- Spectator frames carry the race result to the seated client at race start (inherent to the upstream protocol); betting is closed before that, and every public query waits for completion.
- Refund and payout text uses plain chat lines, not retail text.
- Database failover and a lost COMMIT acknowledgement are not qualified; a failing racing database can block a map tick (about 3 s per attempt) until it recovers.
- Graceful shutdown: a console Ctrl+C stop did not stop the server under the headless harness, **with racing disabled and with the pre-racing baseline binary (Oct 29) too**, so this is inherited from the baseline/harness, not introduced by racing. Graceful-stop behaviour remains unqualified; stop the map server with its normal operator procedure and rely on the qualified restart recovery. An abrupt stop (kill) mid-race was qualified: restart resumes, nothing is quarantined (`live_hardstop.py`).
- Map-loop cost at the normal 900 s period, undisturbed: p50 1.4 ms, p95 3.1-3.5 ms, p99 5.8-9.6 ms, max 22-76 ms per tick (300-tick windows, `[ChocoboRacing] tick time ...`; ticks over 250 ms log `slow tick`). Demonstrated defect, now mitigated: with the racing table locked for 70 s, each failed attempt blocked the map loop about 9 s (the client library repeats a timed-out read) every ~19 s. The racing connection now uses 2 s timeouts and backs off 30 s doubling to 120 s after a failure (a stalled database costs a few seconds per minute, not half the time). The mitigated build did not reproduce a blocked tick in two later lock runs, so its stall behaviour is **not conclusively measured**; repeat `live_tickload.py` on the target host.
- Linux: portable HMAC verified byte-identical on Windows; Linux g++ compile+run of `codec_probe` / `test_linux_hmac.py` is now qualified (see LINUX-HMAC-PORTABILITY.md). Full map-server Linux link remains HOLD. The autotools sources list is generated from the Visual Studio projects and picks up the crypto sources.

## Linux qualification procedure (outstanding)

No Linux or WSL distribution is installed on the qualification host, so none was run (nothing was installed). On a Linux build host:
1. `./autogen.sh && ./configure && make` (this tree builds with autotools; sources come from the Visual Studio projects through `gensources.sh`, which already lists `racingpayloadcrypto.cpp`, `chocoboracingutils.cpp`, `chocobo_playback.cpp`). There is no CMake build in this repository.
2. Build `tools/tests/chocobo-racing-integration/codec_probe.cpp` with `src/map/utils/racingpayloadcrypto.cpp` (no bcrypt) and run `test_hmac_portable.py <that binary>`; it must report all vectors equal.
3. Run `test_service.py --native-probe <that binary>`.
4. Point a disposable MariaDB at the racing SQL and repeat the live suites that apply (`live_racing.py` is Windows-launch specific; adapt its server start).

## Combined retail-client acceptance checklist

Run on a disposable server with the owner's retail client, racing + betting + spectator enabled, short period if desired.

1. Zone into Chocobo Circuit: race announcements appear in order (field, betting open, closing notice, start, result).
2. Tote boards and the entrant list show the published field; `!chocorace`, `!chocorace entrants <n>`, `!chocorace results` agree.
3. Counter NPCs: menu opens, race/pair/quantity selectable, price correct, odds screen shows pool odds (no fabricated odds), a closed counter says closed.
4. Buy a ticket: gil drops by the exact price, one ticket arrives with the right race/pair, full bag refused cleanly.
5. Trade a ticket to another character; it still redeems for its holder.
6. After the race: winning ticket pays the quoted amount once, losing ticket can be disposed, an old ticket is refused, duplicate trade refused.
7. Spectator (needs `chocobo_racing_spectator: 1`): from the grandstand at race start the race plays through; **all eight entrant names show (four per half)**; intro halves and payout answer appear; the event ends on its own. Repeat with two characters seated together (both see the same race), have one disconnect mid-playback (the other continues, the next race plays for both on re-entry), and zone away mid-playback (the character is released and can watch again next race). Outside the grandstand nothing starts. Playback recovery if a client sticks: see PLAYBACK-ACCEPTANCE.md.
8. Restart the server mid-race and mid-betting: schedule resumes, no ticket or gil is duplicated or lost.
9. Safe disablement: with tickets held and unresolved nothing outstanding, set `chocobo_racing_spectator: 0` and restart (playback stops, betting continues); then `chocobo_racing_enabled: 0` and restart (nothing racing-related appears; tickets stay in bags and cannot be redeemed until racing is re-enabled). Re-enable and confirm held tickets still redeem.
10. Record anything that differs from retail (text, timing, camera) in the issue; none of it is assumed correct.

## Evidence

See `RELEASE-EVIDENCE.md` for exact commit/tree identities, test totals, timings and the closeout record.
