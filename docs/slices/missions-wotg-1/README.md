# Slice: missions-wotg-1

WotG mission gap pack vs LSB ee1f794: M07 Purple BCNM + sourced NPC/CS hooks for M09,14,19,21-deferred,23,24,31–33,37-deferred,41-deferred,46-partial,50,51-deferred,54-deferred.


## SQL note (merge hygiene)

BCNM **2721** (`purple_the_new_black`) and its `bcnm_battlefield` rows live **only** in
`sql/slices/missions-wotg-1/01_purple_bcnm_and_spawns.sql` — not in `sql/bcnm_info.sql` /
`sql/bcnm_battlefield.sql` dumps — so this branch merges cleanly with #148
(`fix/bcnm-dynamic-fights`), which inserts before `ENABLE KEYS` after bcnm 1307.

## Vars (DSP named; avoid shared `MissionStatus`)

| Mission | Var | Values |
|---------|-----|--------|
| M07 Purple | `PurpleTheNewBlack` | 0 CS2 → 1 BCNM → 2 CS6 |
| M09 Dancers | `DancersInDistress`, `DancersQuizOption`, `DancersMustZone` | 0→1→2 |
| M14 Nation | `NationOnTheBrink`, `NationFlagUnclaimed` | 0→1 (hatch); 2–5 post-instance CS |
| M19 Betrayal | `BetrayalAtBeaucedine` | 0→1 fight→2 CS16→3 CS30 |
| M23 Dungeons | `DungeonsAndDancers` | 0→1; 2 post-instance |
| M24 Distorter | `DistorterOfTime` | 1 post-Ruhotz |
| M31 Prelude | `PreludeToAStorm` | 0→1; 2 post-Ghoyu |
| M32 Storm | `StormsCrescendo`, `StormsCrescendoTimer` | 0→1→…→4 |
| M33 Beast's Maw | `IntoTheBeastsMaw`, `IntoTheBeastsMawTimer` | 0–5 |

## Deferred (needs DAT / instance / BCNM battlefield rows)

- Everbloom / Ruhotz / Ghoyu mission instances (M14,23,24,31–33)
- BCNM 353 Darkness Descends / 385 Maiden / When Wills fight id
- M21 Proof of Valor full petition suite
- M41 Her Memories quest suite
- M54 Lest We Forget (qm_reset NPC at 0,0,0)
- Beaucedine fork NPC (NOT_CAPTURED in DSP npc_list)
- Zone TextIDs flagged `TODO(ID needs Claude lookup)`
