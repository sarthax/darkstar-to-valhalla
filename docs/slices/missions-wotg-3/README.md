# missions-wotg-3 — WotG free-file requires + Proof of Valor trades

Fill-gaps vs LSB `ee1f794`. Stacked on #160; **reuses** `#160`'s `wotg_proof_of_valor` helper and Raustigne CS **148** (does not re-add them).

## Fixes

| File | Change |
|------|--------|
| `Door_Acolyte_hostel.lua` | `require missions` / `keyitems` / zone TextIDs (Cait Sith gate + Tigress KI) |
| `Rholont.lua` / `Turlough.lua` | `require keyitems` |
| `Coucheutand.lua` | Orc item trades → petition bit 15 (LSB) |
| `RongeloutsNDistaud.lua` | Gnole claw / Prog → petition bit 18; **keeps** Gifts of the Griffon plume trade |

## Deferred

Quiz minigames (Aurfet/Corseihaut/Farouel/Vichauxdat); M22+ instances/BCNMs. Raustigne CS 148 lives on #160.
