# npc-scripts-2 — city Gate: Chocobo Circuit teleports

Additive Lua for the five city `Gate_Chocobo_Circuit` NPCs that exist in
`npc_list` but had no scripts. Ported from LSB `ee1f794`.

## NPCs (5)

| Zone | NPC | CSID | Destination (Circuit) |
|------|-----|------|------------------------|
| Aht Urhgan Whitegate | Gate_Chocobo_Circuit | 132 | -149.900, 0.000, -386.394, rot 192 |
| Bastok Mines | Gate_Chocobo_Circuit | 566 | -509.802, 0.000, -528.480, rot 32 |
| Port Jeuno | Gate_Chocobo_Circuit | 319 | -339.852, 0.000, -308.471, rot 192 |
| Southern San d'Oria | Gate_Chocobo_Circuit | 882 | -488.574, 0.000, -371.233, rot 128 |
| Windurst Woods | Gate_Chocobo_Circuit | 795 | -135.987, 0.000, -527.613, rot 64 |

Destination zone id **70** = `ZONE_CHOCOBO_CIRCUIT` (`src/map/zone.h`).
Return gates inside the Circuit already exist under `scripts/zones/Chocobo_Circuit/npcs/Gate_Chocobo_Circuit.lua`.

## ID sources

- CSIDs + Circuit landing coords: LSB `ee1f794` `scripts/zones/<Zone>/npcs/Gate_Chocobo_Circuit.lua`
- NPC names / presence: `sql/npc_list.sql` (`Gate_Chocobo_Circuit` in zones 50/230/234/241/246)
- Zone id 70: `src/map/zone.h` / `sql/zone_settings.sql`

## Skips
See `SKIPS.md`.
