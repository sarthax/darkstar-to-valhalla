# Chocobo Circuit / Racing backport roadmap

Status: LOCAL OFFLINE POC / PARTIAL PACKET CONTRACT (2026-12-12). No racing implementation has been published or integrated. Linked to [repository roadmap](../ROADMAP.md), [upstream research](LSB_UPSTREAM_REVIEW_2026-12-11.md), DSP Raising #55, PR #86. Baselines: DSP f1b568a47d21e45942e701f164b2566d379e20d5; LSB 0e8e276fd77cb84387d2706c7b8729290aa57edc. Client 30191204_1 must be confirmed locally. Racing is distinct from the raising care-action competition. Historical local audit found no prior racing implementation in the inspected locations; per-feature upstream reference and omitted directories still need reconciliation.

## Status 2026-12-24

The 2026-12-12 status line and local receipts below are history. Racing is built on [`feature/chocobo-racing`](https://github.com/sarthax/darkstar-to-valhalla/tree/feature/chocobo-racing) `7887bd294a`, not merged. Design and limits are in `docs/slices/chocobo-racing/` on that branch.

| Phase | State |
|---|---|
| 0-2 research, simulator, packets | Done; race playback seen in the retail client |
| 3 Circuit grounds and schedule | Done: stands, gates, teleport pads, map point, food shops, city Chocobuck NPCs, crowd and NPC dialog |
| 4 durable results | Done |
| 5 betting | Done; winning and losing tickets redeemed in the retail client (winning case used an edited ticket pair) |
| 6 player-owned chocobos | Not started |
| 7 Chocobucks and rewards | Not started (the city NPCs only open their event) |
| 8 qualification | Partial: branch not yet built on its own; Linux, fault-injection and two-viewer checks open |

## Upstream implementation and evidence

| Merge date | PR | Reference capability |
|---|---|---|
| 2026-10-06 | [#11708](https://github.com/LandSandBoat/server/pull/11708) | Circuit gates and map NPCs |
| 2026-10-06 | [#11711](https://github.com/LandSandBoat/server/pull/11711) | Grandstand entrance/exit, pads |
| 2026-10-06 | [#11716](https://github.com/LandSandBoat/server/pull/11716) | Racing item shops |
| 2026-10-11 | [#11735](https://github.com/LandSandBoat/server/pull/11735) | Recurring announcements |
| 2026-10-11 | [#11744](https://github.com/LandSandBoat/server/pull/11744) (99003c84) | Race packet 0x069 alignment: racer count, stat format, header, nibbles |
| 2026-10-11 | [#11749](https://github.com/LandSandBoat/server/pull/11749) | Persistent result storage |
| 2026-10-12 | [#11757](https://github.com/LandSandBoat/server/pull/11757) (e439b900) | Simulator and recurring races; author reports ~1000 retail captures and ~90% estimated accuracy, not independently measured here |
| 2026-10-15 | [#11767](https://github.com/LandSandBoat/server/pull/11767) (7c569917) | Chocobet ticket purchase/redemption, bindings/storage; NPC betting not included |

Pinned [racing directory](https://github.com/LandSandBoat/server/tree/0e8e276fd77cb84387d2706c7b8729290aa57edc/scripts/globals/hobbies/chocobo_racing) contains simulator.lua, simulator_rules.lua, field.lua, race.lua, schedule.lua, broadcast.lua, betting.lua, toteboard.lua, announcements.lua, stands.lua, pads.lua, chocobucks.lua. [Packet implementation](https://github.com/LandSandBoat/server/blob/0e8e276fd77cb84387d2706c7b8729290aa57edc/src/map/packets/s2c/0x069_chocobo_racing.cpp); [Circuit tests](https://github.com/LandSandBoat/server/blob/0e8e276fd77cb84387d2706c7b8729290aa57edc/scripts/tests/systems/chocobo_circuit.lua); [simulator tests](https://github.com/LandSandBoat/server/blob/0e8e276fd77cb84387d2706c7b8729290aa57edc/scripts/tests/systems/chocobo_racing.lua); [Circuit NPCs](https://github.com/LandSandBoat/server/tree/0e8e276fd77cb84387d2706c7b8729290aa57edc/scripts/zones/Chocobo_Circuit/npcs). Schedule period is 900 seconds; posted field persists before result is calculated. field.lua explicitly TODOs player insertion. chocobucks.lua update/finish empty. Upstream uncertainties include saddle effects, double Gallop, Shadow Apple and possible player bonuses. Do not claim full retail racing.

## Local progress receipts (2026-12-12)

- Simulator candidate `97037d1edcf4c4c2474442ed843bcdafa8bae83c` (parent DSP audit main): OFFLINE SIMULATOR GO, standalone LuaJIT, upstream tuning unchanged. 11 focused groups and 5 Lua syntax checks passed; 100 seeded races produced 25,600 lane samples without reported invariant violations; 0.402 s total. Preserve exact candidate and evidence; no retail accuracy claim.
- Packet preparation candidate `b290288550f355fa19b61fd7601c9e38c4390f0f` (parent simulator candidate): PARTIAL, 6 synthetic decoder tests pass, covering 1–8 entrants, five modes/six-frame sequence, malformed/truncated packets, nibble/stat decode, unknown preservation and consistency. Installed Circuit DAT has substantive event 210 with -5 readiness. No target-client playback capture, serializer or hook implemented in that receipt. Event-start flags, presentation fields and normal exit remain open.
- Proposed successor CHOCOBO-RACING-PLAYBACK-POC-1: bounded offline experimental serializer and disabled-by-default GM-restricted one-shot hook, independent byte fixtures and timeout/abort gates. Not reported complete. No live execution until explicit runtime authorization and shared test environment released. Synthetic DSP trace is not a retail capture. No persistent results, registration, rewards, currency, betting or recurring races in playback POC.
- The owner authorized reuse of existing DSP test environment for AH qualification; future racing runtime must be separately admitted and authorized, with exact executable/client identity, exclusive lease, state reconciliation and rollback. Partial client file provenance is not full stock-client authentication.

All evidence here is agent-reported; no local commit or test independently reproduced by this PR.

## Architecture and phased acceptance

| Phase / work package | Scope | Exit gate (proposed) |
|---|---|---|
| 0 CHOCOBO-RACING-PREP-1 | Recover local research, compare pinned upstream, audit license/provenance, client DAT/packet and DSP SQL/API dependencies; determine missing features vs already ported | Reviewed scope matrix and exact base, no invented IDs or coordinates; no source changes |
| 1 CHOCOBO-RACING-SIM-1 | Pure offline simulator, field generation and rules; seeded RNG and explicit input/output contract; no DB, map-server or live dependence | Repeatable seeds; valid racers, complete rankings, bounds, item/ability/weather cases, evidence-labeled balance, regression against legally available reference fixtures |
| 2 CHOCOBO-RACING-PACKET-1 | DSP 0x069 serializer/decoder contract and old client playback | Golden byte tests, variable racer counts, stat/nibble/header layout and bounded lengths; separately approved 2019 client playback check before acceptance |
| 3 CHOCOBO-CIRCUIT-1 | Zone/NPC IDs, gates, grandstand, teleport pads, shops, schedule/announcements; integrate simulator and presentation | Verified client DAT and collision checks, deterministic scheduling, correct visibility, restart behavior, isolated migration/SQL tests; approved headless/real-client scenarios |
| 4 CHOCOBO-RACING-RESULTS-1 | Durable race field/result, restart-safe lifecycle, toteboard | No result before start, one result per race, replay stable, restart/recovery and stale schedule handling; schema/rollback review |
| 5 CHOCOBO-RACING-BETTING-1 | In-game Chocobet Tickets, exdata, payouts/expiry using game gil | Purchase/refusal/inventory-full, invalid/forged tickets, win/loss/expiry, restart, replay/double redemption and atomic balance/inventory handling; no real-money functionality |
| 6 CHOCOBO-RACING-PLAYER-1 | Personal Chocobo race registration, raising snapshot adapter, eligibility, entry items/strategies, racing class/progression; fill upstream TODO | Evidence-backed rules, entry/refusal and ownership, no mutation of raising stats during simulation, withdrawal/restart handling, fair NPC/player field and results |
| 7 CHOCOBO-RACING-REWARDS-1 | Chocobucks, dyes, Silks, racing rewards/vendors, progression; distinguish exchange from racing items | Currency and reward accounting, duplicate claims, inventory edge cases, 2019 item IDs, equip/unequip and riding/digging/care regression |
| 8 CHOCOBO-RACING-QUAL-1 | Integrated scope and portable feature package(s) | Exact reviewed baseline, dependency manifest, offline/build and approved runtime evidence, no uncontrolled DB/client changes, owner decision for release |

Phases 4 and 5 are separable; persistence must precede scheduled real gameplay/settlement and may be implemented alongside phase 3 before any live recurring races. Player entry and Chocobucks are new design work, not a claim of an upstream port. Do not bypass qualification with a single broad merge.

## Raising/mount prerequisites

Separate targeted LSB-CHOCOBO-DELTA-1, CHOCOBO-LOST-CHICK-2 and CHOCOBO-RIDING-SILKS-1 research/closeout packages. Verify local registered chocobo schema, exdata, stats/abilities, mount representation, server configuration, client IDs and existing tests. Raising need not be rewritten to reuse simulator; use a versioned adapter. Preserve historical tested behavior unless evidence supports change. Do not mandate uncertain LSB balance values. Fixture-driven tests first; later bounded Toolkit/XIHeadless and real-client sessions only by owner authorization.

## Deferred/unknown

Exact pre-feature portable base; any prior local racing work outside audited locations; 2019 packet playback and event compatibility; race classes/entry/progression/reward tables; capture licensing/provenance; DSP storage and transactional semantics; race recovery across process restart; current Valhalla deployment. Upstream tests are reference only. Preserve all current branches and release tags. New slices require explicit prerequisites and clean apply/build checks; no new tags now.
