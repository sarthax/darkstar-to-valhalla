# Slice: missions-cop-3

CoP chapters 2–8 finishability pack vs LSB `ee1f794`, additive on `main` @ `03aa232`.
Uses inventory from CoP remaining-gaps audit. Overlaps with open `feat/missions-cop-2` (#83 / upstream #222)
on Sealions OTB / Darkness Named / AlTaieu — Claude should merge carefully.

## Status ladders ported

| Mission | Change |
|---------|--------|
| 3-5 Darkness Named | Single `PromathiaStatus` 0→5 (Monberaux/Ghebi/Maw/BCNM 704) |
| 3-1 Call of the Wyrmking | Gustaberg@0→1, Bastok@1→2, Cid@2; drop `VowsDone` gate |
| 2-5 Ancient Vows | Win → Wyrmking + status 0 (no `VowsDone`) |
| 5-1 Enduring Tumult | `_i99` warp-only; Vahzl CS 50 completes; Beaucedine prevZone; Cid 863 |
| 4-1 Sheltering Doubt | `_0p0` CS 7 at status >= 2 |
| 3-3 Road Forks | Cid → TENDING only; Cradle CS 2 |
| 6-4 One to be Feared | CS 15→2, Iron Gate 31→3, BCNM→4, CS 33 complete |
| 7-5 Warrior's Path | Iron Gate 32→1, BCNM→2, CS 34→3, AlTaieu CS 1 race-light + Garden |
| 8-1 Garden | First AlTaieu CS does not grant LIGHT_OF_ALTAIEU |

## Deferred

- 5-2 Desires full LSB bitfield (#10–11)
- 8-1 tower bitfield / Ru'Aern (#21 remainder)
- 8-2/8-3 Fate/Angels full audit (#22)
- AlTaieu LIGHT_STOLEN / AMULET_SHATTERED TextIDs
