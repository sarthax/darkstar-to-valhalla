# Standalone Chocobo Racing simulator

**OFFLINE SIMULATOR GO.** This tool runs the LandSandBoat section simulation on synthetic or explicitly supplied data. It uses LuaJIT, with no connection to a server, client, character, database or network.

## Run it

From the DSP worktree root, run `luajit tools/chocobo-racing-sim/test.lua`, or use the locally qualified Windows runtime (Python 3.11, Lupa 2.8 / LuaJIT 2.1.1774896198):

```powershell
py -3.11 -c "from lupa.luajit21 import LuaRuntime; LuaRuntime().globals().dofile('tools/chocobo-racing-sim/test.lua')"
```

Lua API example:

```lua
local sim = dofile('tools/chocobo-racing-sim/sim.lua')
local input = sim.synthetic(17, 8)
local result = sim.run(input)
print('Winning lane:', result.finishOrder[1])
```

### Input and output

`run(input)` accepts a Lua table and returns a new result; it does not mutate the input. Required fields:

| Field | Contract |
|---|---|
| `raceId` | Integer 0–4294967295, correlation only; does not affect draws or encode a Circuit race number. |
| `seed` | Integer 1–2147483646. Only this seed initializes the simulation RNG. |
| `weather` | 1 Sunshine or 6 Rain, the two weather types selected by pinned LSB Circuit `race.lua`. |
| `chocobos` | Dense Lua array of 1–8 lane records. The harness accepts all those counts; upstream comments identify 8-racer auto fields and 4/6-racer association races. |
| Lane `stats` | `str`, `['end']`, `dsc`, `rcp`: raw integers 0–255 each. No Raising growth or combined-stat cap is applied to simulator inputs. |
| Lane `orders`, `item` | Orders 0 Sprint, 1 Keep Pace, 2 Final Spurt. Item 0 none, 1–9 from the pinned `sectionEvent` enum. |
| Lane `ability1`, `ability2`, `weather` | Ability codes 0–6 (none, Gallop, Canter, Burrow, Bore, Auto Regen, Treasure Finder); bird weather preference 0–10 from pinned Raising enum. Only Rainy (2) affects the current race model. Race weather is separate. |

Validation rejects missing required fields, sparse/oversized lanes, fractional and out-of-range numbers. Only whitelisted fields are copied; extra metadata has no effect. The simulator executes exactly 32 sections with at most eight lanes; generation uses bounded loops and does not do unique-name retries. Each invocation owns a private global environment and Park–Miller integer RNG with Box–Muller normal samples. The compatibility shuffle uses the upstream random-insertion method. Inputs and seed repeat in the documented runtime; cross-runtime bit-for-bit results and parity with LSB's server RNG are outside the contract.

The normalized input is included in the result. `places[lane]` is zero-based, and `finishOrder[place+1]` is the one-based lane; exact distance ties favor the lower lane. `sections[1..32]` contains `from`/`to` arrays of lane positions (0–15 relative playback steps, not absolute distance), and optional `trigger` with upstream `type`, `user`, `targets`, `param`. Mask bit zero represents lane 1; event-dependent fields can be absent. Use `trigger == nil` for no trigger, since zero is a valid straining type.

`diagnostics.samples[section][lane]` gives cumulative `distance`, `netAdvance` including events and initial shift, `runningAdvance` for the running portion of sections 2–32, raw `stamina`, `startingStamina`, and `easedOff`. These are section-step measures, not real speeds or velocities. Stamina can go negative or exceed its starting value; the model uses overdraw and item restoration without hard clamping. Ability effects are visible in the progression rather than emitted as fabricated ability events. `diagnostics.randomDraws` counts underlying uniform draws.

## Recovery, dependency review and provenance

- Reviewed PR [#86 at `4d7d6c8`](https://github.com/sarthax/darkstar-to-valhalla/tree/4d7d6c811f41f8080947310b07a03144e6760100/docs/research), including the upstream review and racing roadmap, read-only. The DSP branch/worktree history and stash review found existing Circuit zone/NPC and Raising/Mounts work but no prior DSP simulator in the inspected refs. The existing local LSB checkout `5f77448970154625fd8a73df60641f1198f3d854` and Kuluu vendored LSB `caa9808fa43ffd0629c5b6e1198db1f09c50ab7d` are distinct references, not the requested pin. The latter contains older racing and packet source. No local copy of the specific retail evaluation dataset/procedure used by upstream was identified.
- LandSandBoat contributors, [PR #11757](https://github.com/LandSandBoat/server/pull/11757), merge `e439b900612599400170dc9e8e5b19d75216478c`; vendored from [`0e8e276fd77cb84387d2706c7b8729290aa57edc`](https://github.com/LandSandBoat/server/tree/0e8e276fd77cb84387d2706c7b8729290aa57edc). Original code distributed under the repository's GNU GPL as provided with the upstream work; the GPLv3 text is in the DSP root `LICENSE` as well. Retain this attribution, the modification notice, and corresponding source with redistributions.

| Pinned source | Dependency and POC decision |
|---|---|
| `scripts/globals/hobbies/chocobo_racing/simulator.lua` | Pure section mechanics given ordered field and weather; uses `xi` enums, `bit`, `switch`, `utils.clamp/range/shuffle/randomEntry`, and `math.randomInt/randomNormal`. Retained with one dated local change: an optional section observer and lifetime extension for the `advance` array it reads. No coefficient, action or RNG call position edited. Original SHA-256 `59a7430883af361699a9a0e5ef102854a23f803e48e888a9c964fd9d45edf8a4`. |
| `simulator_rules.lua` (same directory) | Pure tables indexed by racing enums. Imported unchanged. SHA-256 `2299311b5701497a4b5a4af2c20b6bb9762a4178683210853ac8030a7b49eed5`. |
| `scripts/enum/chocobo_racing.lua` | Pure enums; imported unchanged to preserve values and comments. SHA-256 `472e6f9d1cb42b84b6e67986919291111b0e580a3945d90b947544faaee297fa`. |
| `field.lua` | No server calls in field draw, but couples synthetic NPC templates, curated names, unique-name retry, star cycle and roll odds to the circuit and Raising enums. POC uses a small independent fixture generator; no claim of reproducing field balance. |
| `race.lua` | Loads/saves via map bindings, has cache, time gate, random field/weather and separate intro roll. Simulator does not need these. |
| `schedule.lua` | Wall time, Circuit text and zone globals, grade/color/race ID mapping. Not imported; the POC identifier is independent. |
| `scripts/tests/systems/chocobo_racing.lua` | Pinned file tests delivery-race offers and San d'Oria rental drop-off using a spawned player and packets. It has no simulator assertions. Those integration tests are not executable offline; `test.lua` directly exercises the section engine. |

The adapter uses Lua 5.1 language syntax and LuaJIT `bit` plus `setfenv`. It does not require LSB's Lua/C++ utility bindings or a main DSP Lua process. C++ packet headers were inspected, not copied. The few compatibility enum values in `sim.lua` come from the pinned `data/enums/weather.yaml` and `scripts/enum/chocobo_raising.lua`; these are isolated model values and no DSP client IDs were allocated or changed.

## DSP Raising adapter design (future)

`getChocoboRaisingInfo()` exposes the active `char_chocobos` row keyed by `charid`: map `strength/endurance/discernment/receptivity` directly as raw stat bytes; source ability slots, weather preference, name, sex, color, personality and optional genetics from that row. Confirm enum mappings explicitly (especially personality/temperament and sex), rather than forwarding the DB columns as wire fields. Stage, conditions, aging, and retirement can inform future eligibility once evidenced. `held_item` is a walk find; care energy is not race stamina.

For a registered bird, `getChocoboUserData()` has the four registered stats, two registered abilities and weather in the persisted 32-byte `char_pet.chocobo_user_data`. `getFieldChocobo()` provides the registered appearance and riding measurements, and a zero `fieldChocobo` denotes no registration. Ride speed/time, appearance flags and Silks bonus are not race stats. The registered snapshot lacks complete naming, temperament, sex and racing choices; an active row may describe another bird after retirement, and the all-zero legacy stats case cannot be distinguished from a valid snapshot solely from those bytes. Chococards are a separate exdata format; neither the character primary key nor the existing riding registration is a race-entry or unique bird ID.

Future design: establish eligible raised/card/retired inputs with owner-verified evidence, then snapshot the chosen bird into a race-specific record separate from raising and field-mount registration. That record would need owner/entry identity, stable lane, stats, abilities, appearance metadata, jockey size, order and selected race item; any saddle, class, progression, slots or withdrawal rules require independent evidence. Keep the adapter read-only for gameplay state during simulation, and version the snapshot so replays don't read current mutable stats.

## Future `0x069` integration (research only)

Pinned `src/map/packets/s2c/0x069_chocobo_racing.{h,cpp}` describes five modes:

| Mode | Required data and gap |
|---|---|
| 1: race parameters | Entrant count and weather (`weather << 5 \| count`) are present; high-bit word and two-bit rolling race counter come from the presentation layer, not `raceId`/seed. |
| 2: entrants | Up to 8 × 12-byte records: order/item nibbles, four raw stat bytes, packed ability, weather preference, color, gender, jockey size and temperament. POC has mechanical values but not those presentation attributes. DNA bitfields exist, but pinned `fromLua` leaves them zero. Verify record sizes and bit order against captures. |
| 3: section keyframes | 32 sections, two chunks of up to 16 at indices 0 and 16. Each 12-byte record has four packed `from` bytes, four packed `to` bytes, then user/targets/param/type. The POC provides these values; preserve nil-vs-straining semantics and confirm missing-lane padding and unused trigger values, rather than assuming client rendering from local math. |
| 4: places | Four bytes of per-lane zero-based finishing-place nibbles. POC provides the place vector; shorter field padding and ties need capture-backed client qualification. |
| 5: end | End mode and emission timing are presentation concerns. |

Low nibble is the first lane of each pair. The result is structurally sufficient for positions, events and places, plus the mechanical part of the field/header. It is not a complete playback session: pinned `broadcast.lua` also starts a Circuit event and supplies intro variants, half-race update replies, result/status words and the rolling race color. Exact DSP packet framing/length, mode ordering, event handshake and visuals on `30191204_1` are unverified. Confirm independently from target-client evidence before any serializer or packet mapping. No C++ or Lua gameplay handler is part of this POC.

## Qualification and disposition

11 test groups passed, including 15 rejection mutations and one lane-count sweep across 1–8. The batch ran 100 eight-lane fields (seeds 1–100; 3,200 sections and 25,600 lane samples) with zero invariant failures. Observed raw stamina −1.5044 to 1.2390 and running advance 2.7241 to 7.6598 steps per section. All five Lua files passed Lua 5.1 syntax checks. Performance is a local smoke measurement on Windows / Ryzen 5 5600X, including source loading, validation and diagnostics: approximately 0.40 s for 100 `sim.run` calls (about 4 ms/race), and 0.48 s elapsed for the complete Lua suite. It is not a load test.

Preserved uncertainties: saddle effects and potential player-specific bonuses are absent; duplicate Gallop counts once in the model; Shadow Apple emits an event without a modeled effect. Spore Bomb and the two weather items likewise have event codes and activation rules but no effect implementation in the pinned simulator. These are limitations, not mechanics to fill in. Upstream's estimated 90% retail accuracy was not independently reproduced and is not an acceptance criterion.

Recommended next assignment: a read-only race playback capture/contract qualification package for the target build, with independently sourced field and chunk fixtures and a separately authorized client check. Replay recorded input/outputs before treating the simulator as retail-balanced or designing player entry.

### Coordination record

Base `f1b568a47d21e45942e701f164b2566d379e20d5`; `D:\Claude\dsp-wt-chocobo-racing-sim-1`, branch `codex/55-chocobo-racing-sim-1`. Expected: one worktree, read-only upstream retrieval, static analysis and a modest 100-race qualification batch; actual: one worktree, local source/reference reads, bounded test iterations using the same 100-seed batch. No servers, databases, builds, or client activity. Retain the six tool files and branch; prior closeout candidate `f4c538ef4e9eed8570de147d286a56f3c900f42a` remains in its own worktree. Forbidden-path, slice-scope and staged diff checks passed.

Removed `.racing-gate-files.txt` and the `.race-reference/` downloads: `LICENSE`, `scripts_enum_chocobo_racing.lua`, `scripts_globals_hobbies_chocobo_racing_{field,race,schedule,simulator,simulator_rules}.lua`, `scripts_tests_systems_chocobo_racing.lua`, and `src_map_packets_s2c_0x069_chocobo_racing.{cpp,h}`. Owner controls further qualification and eventual worktree retirement.
