# CHOCOBO-RACING-FIELD-SCHEDULE-1

**OFFLINE RECURRING RACING GO.** A simulated clock drives the Circuit timetable, publishes stable eight-NPC fields and runs the [qualified simulator](../README.md) on the posted snapshots. Completed results are available by full race number.

## Run it

From the DSP worktree root:

```powershell
py -3.11 -c "from lupa.luajit21 import LuaRuntime; LuaRuntime().globals().dofile('tools/chocobo-racing-sim/recurring/test.lua')"
py -3.11 -c "from lupa.luajit21 import LuaRuntime; LuaRuntime().globals().dofile('tools/chocobo-racing-sim/test.lua')"
```

On standalone LuaJIT, run `luajit` with the same script paths. The recurring suite includes the accelerated campaign.

```lua
local root = 'tools/chocobo-racing-sim/recurring/'
local schedule = dofile(root .. 'schedule.lua').new()
local lifecycle = dofile(root .. 'lifecycle.lua')
local race = schedule.race(0)
local now = race.bettingOpensAt
local engine = lifecycle.new({
    schedule = schedule,
    clock = function() return now end,
    repository = lifecycle.memoryRepository(), -- Also the default if omitted.
    fieldSeed = 7531,
    simulatorSeed = 23197,
})

engine.tick()
local posted = engine.getRace(0).field
now = race.startsAt
engine.tick()
assert(not engine.getResult(0))
now = race.endsAt
engine.tick()
local result = assert(engine.getResult(0))
print(posted.chocobos[result.finishOrder[1]].name)
```

`field.lua` also exposes `generate(raceNo, seed)` on its own. It returns `{weather, chocobos}` with eight ordered lanes. The field RNG covers race weather (42% Rain), all NPC attributes and star selection. The engine derives both per-race seeds from the full race number and separate seed roots (`1..2147483646`); the simulator consumes only its own seed. Given the same configuration, inputs and LuaJIT runtime, field and race outcomes are repeatable. These offline seeds are predictable and unsuitable for wagered races.

## Schedule contract

The schedule is pure: `raceNoAt(timestamp)`, `race(raceNo)` and `eventsInSlot(raceNo)` take explicit values. The lifecycle samples an injected clock once per tick. Timestamps are integer Unix seconds within `[-2^40, 2^40]`. The slot starts at `(raceNo + epochOffset) * period`; negative race numbers are supported. Grades cycle C4, C3, C3, C2, C4, C3, C2, C1; color is `raceNo % 4`. The `displayNo` wraps at `0x40000` and `displayId` adds the upstream grade in the upper bits. The repository key is `(scheduleVersion, full raceNo)`. `scheduleVersion` encodes the format revision and effective configuration. The simulator's `raceId` is a 32-bit correlation value derived from the full number; it is never a repository key.

| Configuration | Default | Timetable in scheduling slot N |
|---|---:|---|
| `period` | 900 | Seconds per slot |
| `epochOffset` | 1848287 | Offset in slots relative to Unix epoch |
| `registrationOpen` | 23 | Registration-open event for N+3 |
| `registrationClose` | 29 | Registration-close event for N+2 |
| `bettingClose` | 47 | Betting closes for N; publish field, then emit betting-open for N+2 |
| `bettingCloseNotice` | 53 | Upstream closing notification for N |
| `start` | 359 | Race-start event for N |
| `finish` | 555 | Race-completion boundary for N |

`new(overrides)` validates the six offsets as strictly increasing integers in `[0, period)`, a period from 6 to 2147483647 seconds, and a signed 32-bit slot offset. Unknown settings are rejected. All offsets remain literal seconds: for example, `new({period = 600})` keeps the 359/555 boundaries; `new({period = 300})` requires explicit valid offset overrides. Publication and betting-open share an edge, and the open window is `[bettingOpensAt, bettingClosesAt)`. Registration and betting events are timetable markers only.

## Lifecycle and late ticks

`tick()` returns ordered event records `{kind, key, raceNo, at, observedAt, recovered?}`. `at` is the timetable timestamp, or the current tick for a field restored outside its timetable edge. `observedAt` is the actual tick timestamp. `getRace` returns the schedule metadata, status, posted snapshot and observed timestamps; `getResult` returns a separate snapshot only after completion has been processed by a tick. Queries do not advance time. `started` is recorded before the synchronous simulator call; `result_generated` records a private result. The engine then waits for the completion boundary to make it available. The `result_generated` event contains status metadata only.

| Case | Pinned LandSandBoat | DSP offline policy |
|---|---|---|
| First tick | Posts current through N+2 and returns without replaying announcements. | Accepts edges at the current second, then restores only fields in currently open betting windows. Starting the clock inside a race does not backdate its start. |
| Delayed tick | Replays seconds `max(lastTick+1, now-60)..now`, inclusive. Start posts a missing field, runs, persists, and broadcasts. | Same bounded replay window for timetable events; a start can execute only if its edge is in the window and the race is still live (`now < endsAt`). Start may generate a missing NPC field as upstream does. Expired betting openings are suppressed. Catch-up publication during an open window is marked `recovered`, without inventing a missed opening notification. |
| Skipped race or end | No announcement beyond the lookback; race end comes from the schedule. | Tracked results complete even if their end edge was skipped. A race whose start was missed has no result; posted misses are marked at or after the end. Old slots with no stored record read as `missed` after the watermark reaches their end, without creating a backlog of records. |
| Repeat or wall-clock regression | Ignores `now <= lastTick`, after storing the sampled time. | Keeps a nondecreasing high-water mark; repeats and regressions emit nothing and cannot rewind status or reveal a pending result. |
| Simulator failure | No offline equivalent. | Records `failed` and emits `simulation_failed`; it does not retry or publish a result. |

Tick work is bounded by the 61-second replay window, the active fields tracked by the engine, and the three candidate slots for restoring current fields. The in-memory repository stores historical records for the lifetime of the process, so memory use grows with retained fields and results. It is synchronous, with a fresh repository for each engine and one writer per repository. The `load(key)` and `save(record)` storage seam transfers by-value snapshots; serialized state, cross-process ownership, pruning and durable event delivery are future work. Simulation tests can wrap the same qualified `sim.run` via the optional `simulate` argument.

## Upstream provenance and DSP adaptations

Derived from LandSandBoat contributors, [PR #11757](https://github.com/LandSandBoat/server/pull/11757), merge `e439b900612599400170dc9e8e5b19d75216478c`, read at [pinned revision `0e8e276fd77cb84387d2706c7b8729290aa57edc`](https://github.com/LandSandBoat/server/tree/0e8e276fd77cb84387d2706c7b8729290aa57edc). The derived work is distributed under the upstream GNU GPL; see `LICENSE` in the DSP repository root. Preserve attribution, modification notices and accompanying source on redistribution.

| Pinned source | Offline adaptation |
|---|---|
| `scripts/globals/hobbies/chocobo_racing/field.lua` | Preserves eight templates, scaling/ability/color/weather odds, appearance ranges and independent 31% star joins in their original eligible lanes/slots. A private Park–Miller stream replaces server RNG draws. Name selection is bounded sampling without replacement over indices 12–830. The 815 present names in this range exactly match DSP's `scripts/globals/chocobo_raising_names.lua`; the loader is isolated from DSP globals. Star names are reserved and inserted with fresh copies, including nested stats. Duplicate Gallop is preserved as a possible input; the qualified simulator applies Gallop once. |
| `scripts/globals/hobbies/chocobo_racing/schedule.lua` | Preserves slot formula, grade/color cycles, display wrap and packed grade/display identity. Adds configuration validation, full storage identity and pure schedule descriptors. |
| `scripts/globals/hobbies/chocobo_racing/announcements.lua` | Extracts the early timetable into abstract events, including publication before the opening notification. Adds an explicit close-edge event at 47 and a completion event at 555. Team standings and NPC text/broadcast logic are outside this slice. |
| `scripts/globals/hobbies/chocobo_racing/race.lua` | Retains weather odds, idempotent publication and start-only execution. Replaces map bindings/cache with injected memory storage and explicit result visibility; excludes the presentation-only intro rolls. |
| `scripts/enum/chocobo_racing.lua` | Loads the existing byte-identical vendored enum from the qualified simulator. Raising enum subsets and race weather values follow pinned `scripts/enum/chocobo_raising.lua` and `data/enums/weather.yaml`; these are offline model values. |

Qualification used the simulator at `97037d1edcf4c4c2474442ed843bcdafa8bae83c`, whose parent is DSP base `f1b568a47d21e45942e701f164b2566d379e20d5`. Packet preparation `b290288550f355fa19b61fd7601c9e38c4390f0f`, serializer `d1a78a026d2ee84f10cb546a1d5edaa407fdb114`, and event lifecycle research `a800069392a22567eab1ead7b2d1fc5f14eabb6f` are separate foundations. The recurring candidate is based directly on the simulator commit.

## Qualification

- 18 recurring test groups passed, including exact boundaries, field odds bands and star eligibility, wrapped display and simulator correlation ID reuse, clock recovery, repository isolation, result visibility, and execution through the original simulator. All 11 unchanged simulator regression groups passed, including their 100-race invariant batch. All five added Lua sources passed Lua 5.1 syntax checks.
- The campaign advanced **86,400 injected one-second ticks** through default race slots **0–95**. It recorded **96 completed races, 96 simulator calls, 866 lifecycle events and zero invariant violations**. Each registration event, betting event, start, result generation and completion occurred 96 times. There were 98 field publications: 96 scheduled and two restored on bootstrap. Races 96 and 97 ended the campaign posted, with no result. The finish-order and section-position digest was `674030142` on repeated runs.
- Campaign time was approximately **2.0 seconds** on Windows / Ryzen 5 5600X (Python 3.11, Lupa 2.8, LuaJIT 2.1.1774896198), approximately 2.1 seconds elapsed for the full recurring suite. No real-time wait.

## Future persistence interface

Keep the full race number and an immutable schedule version/configuration under a unique key (add a circuit namespace if more than one configured circuit will share a store). Store the scheduled registration/publication/betting/start/end timestamps and the actual publication, start, result-commit and completion timestamps. Store the field format/generator version, ordered immutable racer snapshot including names, appearance, stats, abilities, strategies and items, race weather, separately stored field and simulator seeds, and simulator build/version. Record status and an update revision or equivalent compare-and-set token. A result should have a format version and immutable payload under the same key.

**Before offering betting:** atomically commit the unique race and deadlines, the exact lane-ordered field and weather, server-private seeds and simulation versions, and the posted status. Only then allow a consumer to open betting within the authorized window for that exact revision. Clients and betting-facing queries must not receive simulator seeds or private results. For real wagers, choose simulator seeds unpredictably and keep them secret while betting is possible. A late-recovered NPC field at start is suitable for this offline engine only; a durable service must distinguish it from a field offered ahead of the cutoff.

The future store needs idempotent insert-if-absent publication, a conditional start claim for a single worker, atomic result commit tied to the claim, and a conditional transition making a committed result visible at or after completion. Persist the scheduler watermark and stable event identities if notifications need recoverable delivery; commit state changes and durable notification records together where applicable. Define how to recognize expired claims, retry from the same immutable inputs/version, and reconcile missing or conflicting state. A crash between running and committing may require recomputation; exactly one accepted immutable result is the durable goal, rather than guaranteeing exactly one physical invocation across a crash. Missed starts and unrecoverable results need an explicit availability/void policy before betting.

**Next milestone:** qualify the repository contract offline with a durable test adapter and fault injection for publication, start claims, result commit and restart. Resolve the race availability policy at betting cutoff before implementing any wager flow.

## Coordination record

Assignment: `CHOCOBO-RACING-FIELD-SCHEDULE-1`. Local worktree `D:\Claude\dsp-wt-chocobo-racing-field-schedule-1`, branch `codex/55-chocobo-racing-field-schedule-1`. Expected resources: one separate worktree, read-only pinned-source retrieval, local Lua checks, the 96-slot campaign and simulator regressions. Actual use: one worktree, upstream source reads in memory, bounded repeat campaign and regression runs, Lua 5.1 syntax and local diff/scope checks. Retained evidence: this receipt, the executable test suite and local candidate commit. No disposable files were created or removed. Retain the worktree for review; the assignment owner controls eventual worktree retirement. There was no server/client launch, database access, native playback, remote publishing or merge.
