# missions-wotg-3 — WotG free-file requires + Proof of Valor trades

Fill-gaps vs LSB `ee1f794`. Shares `ProofOfValor*` charvars / helper with #160 (identical helper+TextIDs; no MissionStatus reuse).

## Fixes

| File | Change |
|------|--------|
| `Door_Acolyte_hostel.lua` | `require missions` / `keyitems` / zone TextIDs (Cait Sith gate + Tigress KI) |
| `Rholont.lua` / `Turlough.lua` | `require keyitems` |
| `Coucheutand.lua` | Orc item trades → petition bit 15 (LSB) |
| `RongeloutsNDistaud.lua` | Gnole claw / Prog → petition bit 18 |
| `wotg_proof_of_valor.lua` + TextIDs | Same as #160 so packs compose |

## Deferred

Quiz minigames (Aurfet/Corseihaut/Farouel/Vichauxdat); Raustigne CS 148 (#113); M22+ instances/BCNMs.
