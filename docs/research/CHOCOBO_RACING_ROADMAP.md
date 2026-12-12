# Chocobo Circuit / Racing backport roadmap

Status: PROPOSED / PAUSED. No implementation started or authorized. Linked to [repository roadmap](../ROADMAP.md), [upstream research](LSB_UPSTREAM_REVIEW_2026-12-11.md), DSP Raising #55, PR #86. Baselines: DSP f1b568a47d21e45942e701f164b2566d379e20d5; LSB 0e8e276fd77cb84387d2706c7b8729290aa57edc. Client 30191204_1 must be confirmed locally. Racing is distinct from the raising care-action competition. Recover any local racing work and exact previous LSB revision first.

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

Exact pre-feature portable base; prior local racing work; 2019 packet playback and event compatibility; race classes/entry/progression/reward tables; capture licensing/provenance; DSP storage and transactional semantics; race recovery across process restart; current Valhalla deployment. Upstream tests are reference only. Preserve all current branches and release tags. New slices require explicit prerequisites and clean apply/build checks; no new tags now.
