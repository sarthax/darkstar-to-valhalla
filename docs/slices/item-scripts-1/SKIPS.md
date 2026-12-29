# Skips (item-scripts batch)

## Open upstream PRs (sarthax/darkstar-to-valhalla) — do not touch

| File | PR |
|------|-----|
| `qiqirn_mine.lua` | open PR touching scripts/globals/items |
| `roast_trout.lua` | #180 (food/blink) |
| `cheval_salmon.lua` | open PR |
| `bottle_of_dawn_mulsum.lua` | open PR |
| `bottle_of_shepherds_drink.lua` | open PR |

## Missing scripts deferred (need IDs / APIs not in this core)

| Reason | Examples |
|--------|----------|
| Gate glyphs need `TELEPORT_*_GLYPH` enums + destinations not in `scripts/globals/teleports.lua` | 4187–4195 city gate glyphs |
| Party AoE helpers (`forMembersInRange`) absent in DSP Lua bindings | `flask_of_healing_powder`, healing/mana mist, lucid wings |
| `scroll_of_instant_retrace` needs campaign allegiance + `TELEPORT_RETRACE` | 5428 |
| `bottle_of_catholicon` / `+1` — LSB uses `itemUtils.removeMultipleEffects` (count 3); portable later via panacea effect list with capped removes | 4206, 4208 |
| Complex anima / memory / feather / remnant firefly / serinette / dice / incense scripts | 5256–5293, 5349, 5398–5401, 5424–5425, 5497–5502, … |
| Enchanted gear whose LSB script depends on `hasEquipped` / `effectSourceType` / latents not mirrored yet | many rings/earrings/weapons in missing list |
| No LSB script at ee1f794 to port | 185 usable rows (see analyzer `no_lsb_source`) |
| Spell-teach scrolls | 379 `scroll_of_*` (not instant/utility) |
| Armor `level > 90` | filtered out |
| Zero activation/animation usable rows (crystals etc.) | non-scripted |

## Analyzer false positives (not changed)

- Food scripts where LSB `FOOD_HP`/`FOOD_MP` maps to DSP `MOD_HP`/`MOD_MP` (same effect)
- `addMod`+`delMod` double-count vs LSB `effect:addMod` only
- Commented-out `MOD_FOOD_MEVAP` / HQ synth lines (already disabled; mods absent in both trees)
- Medicine `MEDICINE` duration-only diffs on potions

## Wrong-filename note

`bowl_of_soy_ramen+1.lua` / `bowl_of_miso_ramen+1.lua` left in place; correctly named `_+1` copies added so `PItem->getName()` resolves.
