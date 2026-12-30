# fix/teleports-items-1

Additive teleport infrastructure + the item scripts blocked on missing `TELEPORT_*` destinations.
Base: `03aa232`. Destinations from LSB `ee1f794` `scripts/globals/teleports.lua`.

## Infrastructure

| File | Change |
|------|--------|
| `scripts/globals/teleports.lua` | Enums 30–53 + destination `setPos` helpers |
| `scripts/globals/effects/teleport.lua` | Dispatch branches for those powers |

Enum numeric values are DSP-local (continue after `TELEPORT_LUFAISE = 29`). Coordinates/rot/zone are LSB’s.

## Items (24)

### Gate glyphs (4187–4195)
bastok_mines/markets, port_bastok, eastern/western/northern_san_doria, windurst_waters, port_windurst, windurst_woods

### Nation / city earrings (16039–16050)
kingdom, republic, federation, duchy, selbina, mhaura, rabao, kazham, norg, safehold, empire, nashmau

### Chocobo stable gear
| ID | Script | Dest | Visit gate |
|----|--------|------|------------|
| 13179 | kingdom_stables_collar | CHOCO_SANDORIA (230) | `isZoneVisited(230)` |
| 13180 | republic_stables_medal | CHOCO_BASTOK (234) | `isZoneVisited(234)` |
| 13181 | federation_stables_scarf | CHOCO_WINDURST (241) | `isZoneVisited(241)` |

## ID sources
- Destinations: LSB `ee1f794` `scripts/globals/teleports.lua` (`CHOCO_*`, `*_EARRING`, `*_GLYPH` rows)
- Zone ids: match `sql/zone_settings.sql` (230/234/241/…)
- Visit API: DSP `isZoneVisited` (LSB `hasVisitedZone`); msg 56 per existing `savage_top_+1.lua`

## Skips
None in this blocked set. Other deferred teleports (cutter fireflies / remnant cages / retrace) remain out of scope.
