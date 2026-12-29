# missions-toau-4 — ToAU finishability (free files)

Fill-gaps only vs LSB `ee1f794`. Avoids toau-1/2/3 owned hubs (Whitegate Zone/Naja/Imperial, Arrapago prevalence, Caedarva Zone, package NPCs, etc.).

## Fixes

| File | Change |
|------|--------|
| `Nyzul_Isle/instances/path_of_darkness.lua` | `require missions` for `PATH_OF_DARKNESS` |
| `Navukgo_Execution_Chamber/npcs/_1s0.lua` | `require missions` for Shield of Diplomacy CS 2 |
| `Alzadaal_Undersea_Ruins/Zone.lua` | `require keyitems` for `ASTRAL_COMPASS` grant |
| `Alzadaal_Undersea_Ruins/npcs/_20m.lua` | Remove debug `print("NO REQS")` |
| `Lower_Jeuno/npcs/Faursel.lua` | `require settings` for `ENABLE_TOAU` Road to Aht Urhgan gate |

## Local test

- Path of Darkness instance complete → Alzadaal CS 7 with status 2
- Shield of Diplomacy: Navukgo zone CS 1 → gate CS 2 → BCNM
- Undersea Scouting region CS 1 → Astral Compass
- Faursel offers Road to Aht Urhgan when `ENABLE_TOAU=1`
