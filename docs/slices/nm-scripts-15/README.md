# nm-scripts-15 — missing pre-Adoulin NM scripts (batch 15)

LSB `ee1f794` ports. Exact `mob_spawn_points` names. Open vonmichaeljohnson PR file lists + branch tips grepped before writing (414 owned mob scripts skipped).

## New missing scripts (17)

| Zone | Mob | Notes |
|------|-----|-------|
| Halvung | Copper Borer | Blaze spikes + fire AE |
| Alzadaal Undersea Ruins | Armed Gears | JobSpecial + gears family mixin |
| Arrapago Reef | Euryale | Petrify AE |
| Grauberg [S] | Kotan-kor Kamuy | Stun AE |
| Vunkerl Inlet [S] | Judgmental Julika | HP drain AE |
| Outer Horutoto Ruins | Legalox Heftyhind | DA 75 + Stoneskin + Slow AE |
| Toraimarai Canal | Canal Moocher / Konjac | Plague / HP drain |
| Gusgen Mines | Aroma Fly | Poison AE + IDLE_DESPAWN |
| Maze of Shakhrami | Aroma Crawler | Slow AE + IDLE_DESPAWN |
| Qu'Bia Arena | Son of Anansi | Poison AE (Anansi deferred — upstream #148) |
| Ordelle's Caves | Donggu | DA + Blind AE |
| Rolanberry Fields [S] | Erle | TA + MDEF + wind AE |
| Fort Karugo-Narugo [S] | Demoiselle Desolee | Paralysis AE |
| Meriphataud Mountains [S] | Centipedal Centruroides | DA 100 + Poison; MOD_MOVE |
| Riverne A01/B01 | Cloud / Strato Hippogryph | Weight AE |

## SQL

n/a — no pool/group/spawn edits. Anansi.lua and pool 117 cmb fill dropped (existing Valhalla data; upstream #148 owns Anansi).

Shared pools left alone: Legalox (69), Canal_Moocher (2491), Konjac (619).

## Skips

See `SKIPS.md`.
