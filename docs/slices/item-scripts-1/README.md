# fix/item-scripts-1

Usable / food / enchant item scripts ported or fixed against LSB `ee1f794`.
Base: `03aa232`. Cap filter: armor `level <= 90` where applicable; consumables from DSP `item_usable`.

## Items in this branch (26)

| ID | Name | Change |
|----|------|--------|
| 4203 | vitality_potion | **add** (missing) — VIT_BOOST 7 / MEDICINE 900s from LSB |
| 5824–5826 | lucid_potion_i/ii/iii | **add** — HP 500/1000/2000 × ITEM_POWER from LSB |
| 5827–5829 | lucid_ether_i/ii/iii | **add** — MP 250/500/1000 × ITEM_POWER from LSB |
| 5830–5831 | lucid_elixir_i/ii | **add** — 50%/75% HP+MP from LSB |
| 6459 | bowl_of_soy_ramen_+1 | **rename** `bowl_of_soy_ramen+1.lua` → `bowl_of_soy_ramen_+1.lua` (item_basic/usable name) |
| 6461 | bowl_of_miso_ramen_+1 | **rename** `bowl_of_miso_ramen+1.lua` → `bowl_of_miso_ramen_+1.lua` |
| 15444–15451 | craft belts (8) | **fix** — drop undefined `MOD_SKILL_*`; drop undefined `MOD_SKILL_*` only; keep existing 120s duration/power 3 |
| 15452 | fishermans_belt | **add** — FISHING_IMAGERY power 2, 7200s from LSB |
| 15453 | lugworm_belt | **add** — dispense lugworm ×12 (item 17395) |
| 15454 | little_worm_belt | **add** — dispense little_worm ×12 (item 17396) |
| 15300 | nebimonite_belt | **add** — dispense nebimonite ×1 (item 4361) |
| 15865 | runners_belt | **add** — DEX_BOOST 3 / 60s from LSB |
| 15866 | acrobats_belt | **add** — AGI_BOOST 3 / 60s from LSB |
| 15867 | sultans_belt | **add** — STR_BOOST 10 / 60s from LSB |

## Skipped (this batch / global notes)

See `SKIPS.md`.

## ID sources

- Effect values / durations: LSB `ee1f794` `scripts/items/<name>.lua`
- Dispense item ids: LSB `scripts/enum/item.lua` + `sql/item_basic.sql` (`lugworm` 17395, `little_worm` 17396, `nebimonite` 4361)
- Imagery skill mods: existing `scripts/globals/effects/*_imagery.lua` (`MOD_WOOD`, etc.)
- DSP patterns: `strength_potion.lua`, `hi-potion.lua`, `elixir.lua`, `samsonian_belt.lua`, `pellet_belt.lua`

## Local test checklist

- [ ] `luac5.1 -p` on each new/changed script (done in agent)
- [ ] Use vitality potion / lucid potion I / craft belt / lugworm belt / runner's belt in-game
- [ ] Confirm soy ramen +1 loads (filename with `_+1`)
