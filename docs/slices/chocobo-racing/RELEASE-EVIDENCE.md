# RACING-FINAL-1 evidence (issue #87)

Qualified on Windows 10, MSVC 2019 Release x64, MariaDB 12.3 (private disposable instances on ports 33931/33983/33984), LuaJIT via lupa, headless test client. Never against the owner's live server or any production database. Live server processes were not touched.

## Identities

| What | Identity |
| --- | --- |
| Qualified code state (last non-documentation commit) | `09d8298b7e73ff3b721d063a308748452a24ec1b`, tree `2774b8d30b07acff2e7f403faffbc64cd22851e8` |
| Release candidate head (adds documentation only) | the head of `codex/87-racing-final-candidate` (this file's commit) |
| #110 betting baseline | `5d1cb1de1061c32dd3c00cee60031af87446f8b0` |
| #113 betting safety (merged in unchanged) | `2c13b8c4f6e25681fe845f61d46bb036740ceaf8` |
| #114 spectator | `220be8e3c113e8efeae781946a687949f1fb2c05` |
| Operator recovery branch | `a67f467ea22a5b92451d4d62b78ac8b6bf68bd81` (`codex/87-racing-operator-recovery`) |
| DSGame-server_64.exe (built at commit `57f5a25afd`; later commits changed Lua, SQL, docs and tests only) | 1,671,168 bytes, sha256 `31bd7364...762e` prefix `31bd7364476813762e5d` |
| DSSearch-server_64.exe | sha256 prefix `d833842b50750d18804c` |

History is preserved: spectator and #113 are separate commits joined by `--no-ff` merges; nothing was reset or rewritten.

## Results (all on the qualified tree unless noted)

| Suite | Result |
| --- | --- |
| Betting mutation helper (`test_betting_mutation.lua`, Lua 5.4 via lupa) | 95/95 |
| Betting model, real Lua + MariaDB (`test_betting.py`) | 78/78 (70 from #113 plus 8 operator-resolution checks) |
| Circuit packets/commands (`test_circuit.py`) | PASS |
| Service/codec/native HMAC (`test_service.py`, CNG probe) | PASS |
| Spectator frames vs offline writer (`test_playback.py`) | PASS: 4 races byte-identical; intro draw deterministic, distribution near upstream |
| Repository campaigns (`test_repository.py`) | PASS: 86,400 ticks, 96 races logical = public, restarts campaign digest identical to normal campaign, 98 field snapshots match |
| Portable HMAC (`test_hmac_portable.py`) | 168 vectors (6 key lengths x 14 payload lengths incl. block boundaries) x 2 binaries (CNG, portable) all equal Python hmac |
| Real servers: racing lifecycle (`live_racing.py`) | 15/15 |
| Real servers: circuit announcements, boards, odds, commands, operator command (`live_circuit.py`) | 23/23 |
| Real servers: event 210 playback probe (`live_playback.py`) | 11/11 |
| Real servers: spectator (`live_spectator.py`) | 16/16 |
| Real servers: betting (`live_betting.py`) | 26/26 |
| Real servers: abrupt stop and restart (`live_hardstop.py`) | 4/4 |

Live betting covers: 28 tickets in one event (all pairs), exact gil charged, rows = tickets, race identity (wrapped number) bound, odds packet from the pool, close boundary, race completion, one winner paid exactly once, 27 losers disposed, economic conservation, restart recovery, repeat-safe recovery, missing-table/old-schema closed counters.
Fault edges (before/after effect and before/after commit acknowledgement for charge, issue, trade removal, win/refund credit, disposal, final SQL), duplicate redemption, stale/wrong tickets, serial overflow and the 60 s grace refund are covered by the helper and model tests, not by real-server fault injection.

## Performance

`[ChocoboRacing] tick time` log lines over 300-tick windows with a deliberately dense 30 s period: avg 6.05-9.04 ms, max 60-110 ms. The 900 s production period does one race-edge of work per 15 minutes. A failing racing database can still block a tick for about 3 s per attempt (unchanged, documented).

## Successor (post-#115) results

| Item | Result |
| --- | --- |
| Graceful shutdown (console Ctrl+C) | Server kept running for 40 s with racing **disabled** and with the pre-racing baseline `DSGame-server_64.exe` (Oct 29) alike: inherited from the baseline/harness, not racing. |
| Spectator lifecycle (`live_spectator_lifecycle.py`) | 10/10: two simultaneous spectators get the same race with six frames each; the first is answered from its own copy; one disconnects mid-playback; the other still gets the next race's session; zoning to another zone mid-playback releases the player and later gets no stale reply; re-entering the grandstand yields a fresh, fully answered session; map server stays up, no racing errors. |
| Tick time, normal 900 s period, undisturbed | windows: avg 1.69-2.01 ms, p50 1.36-1.46, p95 2.8-3.5, p99 5.8-9.6, max 22-114 ms |
| Controlled database stall (table lock 70 s), pre-fix build | slow ticks of 9.0 s every ~19 s (up to 4.6 s partial), p99 4.6 s, max 9.03 s: defect demonstrated |
| Same, after fix (2 s timeouts, 30-120 s backoff) | no tick over 250 ms logged in two runs; **not conclusive** that the stall was exercised; repeat on target host |
| Linux CMake/HMAC | not run: no Linux/WSL distribution installed; exact procedure in RELEASE-CANDIDATE.md (and the repository has autotools, not CMake) |

## Remaining database fault-injection gaps (reviewed, not built)

Covered by the helper and model tests: all five mutation types at ten success/fault edges including before/after commit acknowledgement and before/after effect. Not covered by real-server injection: a lost acknowledgement on the real MariaDB connection, a connection reset between the gil debit and the `charged` write, and server failover. Existing infrastructure that could be reused later without a new framework: kill the racing connection from a second session (`KILL CONNECTION`) at a chosen moment in `live_betting.py`, and the 5-point `after`/`sql` fault hooks already in `test_betting.py`. These stay owner-acceptance and staging items.

## Not qualified

Linux compile/run (no toolchain here); graceful signal shutdown; database failover and lost COMMIT acknowledgement; real-server fault injection of lost acknowledgements; retail rendering of any screen; retail text for refunds and payouts; multi-spectator, disconnect and zoning mid-playback beyond the post-end release check.

## Closeout record

Disposable worktree outputs under `tmp/` and the private stacks were removed after the evidence below was copied; the evidence folder is `D:\Claude\dsp-evidence-racing-final` (run logs and result JSON for each suite). No production access, deployment, activation, migration or merge occurred.
