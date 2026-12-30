# missions-cop-5 — CoP free-file finishability (requires + gates)

Fill-gaps vs LSB `ee1f794`. Does **not** touch open CoP-3/CoP-4 owned files.

## Fixes

| Area | Change |
|------|--------|
| Road Forks Windurst NPCs | `require missions` (+ `keyitems` where KI used): Yoran-Oran, Yujuju, Honoi-Gomoi, Kyume-Romeh, Ohbiru-Dohbiru |
| Road Forks San d'Oria / Calm Before | `require missions`: Guilloud, Overgrown Ivy, Cryptonberry*, qm8, Dalham, qm4 |
| Mothercrystals telepoints | Shattered Telepoint ×3: `require keyitems`; Dimensional Portal ×3: `require missions` |
| Three Paths / Dawn access | Port San d'Oria Zone + Anoki; La Theine qm3; Southern San d'Oria Zone; Wilhelm; Meret/Yurim; Ru'Hmet `_0zy` (+ TextIDs) |
| Lost City sewer `_0q1` | Complete at `PromathiaStatus == 2` (Valhalla Despachiaire CS 0x66 sets 2, not LSB 1) |
| Pso’Xja Enduring entry | CS 1 only when `prevZone == 111` (Beaucedine Glacier) |

## Deferred (owned elsewhere / status ladders)

CoP-3 (#123) / CoP-4 (#152) files; Darkness Named / Warrior’s Path / One to Be Feared status rewrites; Desires bitfield port.
