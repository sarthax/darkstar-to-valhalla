# missions-toau-5 — ToAU Unraveling Valhalla delta on #222

Stacked on upstream #222 / `feat/missions-cop-2`. Keeps #222's Unraveling fix (`option==1`, `AhtUrganStatus`, `0x273E` paren). Adds only the Valhalla delta below.

## Fixes

| File | Change |
|------|--------|
| `RuLude_Gardens/npcs/Pherimociel.lua` | Gate offer on `AhtUrganStatus==0`; CS **10099** `needToZone(true)`; warp `(0,0,0)` zone 51 so Wajaom CS 11 fires |
| `Mhaura/Zone.lua` | `require settings` for `ENABLE_TOAU` boarding gate |

## Deferred (owned elsewhere)

- `the_black_coffin.lua` missions require → feat/missions-toau-2
- Wajaom `onEventUpdate` / zone-in → toau-2 / #125
- Package IS / Caedarva / Abquhbah / Nyzul lamp → #125 / #155
