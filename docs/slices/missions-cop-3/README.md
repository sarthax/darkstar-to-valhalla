# Slice: missions-cop-3

CoP finishability vs LSB `ee1f794`, additive on `feat/missions-cop-2` (#222).
**Never reuses Valhalla `PromathiaStatus` values.** New LSB steps use separate charvars.

## Valhalla ladders kept

| Mission | PromathiaStatus |
|---------|-----------------|
| 3-5 Darkness Named | 0→1 (Monberaux) → Shrouded 1→2 → BCNM 2→3 → Monberaux CS 75. Gems via `PXPassGetGems` only |
| 3-1 Wyrmking | `VowsDone` + Gustaberg CS 906; Port Bastok Status 0→1; Cid @ Status 1 |
| 5-1 Enduring | `_i99` completes + `LIGHT_OF_VAHZL`; Promyvion-Vahzl CS 50 is Desires-only |
| 7-5 Warrior's Path | Completes in BCNM → Al'Taieu; Garden CS grants `LIGHT_OF_ALTAIEU` |

## Additive (separate charvars / no status reuse)

| Step | Charvar / note |
|------|----------------|
| Iron Gate CS 32 | `WarriorsPathGate` (0/1); does **not** change `PromathiaStatus` |
| Monberaux del amulet | KI **579** literal (not 708) |
| Enduring Cid reminder | CS 863 when Status > 1 (dialog only) |

## Deferred

- LSB Darkness Named Status 2/3/4/5 ladder (would collide with Valhalla Status 3 = battle won)
- LSB Warrior Path Status 1→2→3 + Al'Taieu race-light steal
- LSB Enduring complete-in-Promyvion
