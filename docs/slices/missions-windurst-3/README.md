# Slice: missions-windurst-3

Windurst nation finishability pack vs LSB `ee1f794`, seeded from Windurst remaining-gaps inventory.
Avoids `feat/missions-windurst-1` owned files.

## Fixes shipped

| Item | Change |
|------|--------|
| M1-3 Giddeus | Both offerings → `MissionStatus` **3** (was 2) |
| M1-3 Waters | Region at status **3**; CS 146 → status **4** |
| M2-1 Fossil Rock | Apply rolled `randfoss` immediately |
| M4-1 Magicite | Lion CS via other-KI check; MissionStatus 4 on each KI (Valhalla Lion CS) |
| M4-1 `_6r8` | permit only; `_6r9` still addMission |
| M5-1 Fei'Yin | Drop `prevZone==111` for intro CS |
| M5-1 Qu'Bia | Burn seal only on mission 14 + status 11 |
| M5-1 `_6q2` | Final Seal completion before Jeuno KI; STAR gate on 0x99 |
| M5-2 HT Zone | CS **215** return with SHADOW_FRAGMENT |
| M3-1 Kupipi / Hakkuru | Status 4 / 3 reminders |
| M7-1 `_4pc` | Oils dead → status **2** |

## Deferred

- STAR_CRESTED_SUMMONS grant on mission-board accept (12/15) without editing rotz-owned `missions.lua`
- Outer Horutoto gizmo distinct CSIDs; Zubaba first-time/repeat split
- Moon Reading (no DSP zone scripts)
