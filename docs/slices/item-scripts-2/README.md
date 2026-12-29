# fix/item-scripts-2

25 missing dispense/usable scripts ported from LSB `ee1f794` (item box → `addItem`).
Base: `03aa232`. Independent of batch 1.

## Items

| ID | Script | Dispenses |
|----|--------|-----------|
| 4197 | rusty_bolt_case | rusty_bolt 17335 × random 10–20 |
| 5286–5293 | cluster_of_*_memories (8) | memory items 1606–1613 ×12 |
| 5443 | magnus_stone_pouch | magnus_stone 19262 ×99 |
| 5735 | cotton_coin_purse | piece_of_alexandrite 2488 × random 5–20 |
| 5810 | creel_of_moat_carp | moat_carp 4401 × random 6–12 |
| 5811 | creel_of_forest_carp | forest_carp 4289 × random 6–12 |
| 11861–11862 | hikogami/himegami_yukata | super_scoop 17003 ×1 |
| 14532–14533 | otoko/onago_yukata | muteppo 5360 ×99 |
| 14534–14535 | otokogimi/onnagimi_yukata | datechochin 5361 ×99 |
| 15289 | bolt_belt | bronze_bolt 17339 ×99 |
| 15296 | tathlum_belt | tathlum 17298 ×8 |
| 15880 | key_ring_belt | skeleton_key 1115 ×1 |
| 15926 | bronze_bandolier | bronze_bullet 17343 ×99 |
| 15927 | pinwheel_belt | pinwheel 17309 ×99 |
| 16120 | redeyes | angelwing 5441 ×99 |

## ID sources

- Behavior: LSB `ee1f794` `scripts/items/<name>.lua`
- Dispense ids: LSB `scripts/enum/item.lua` cross-checked in `sql/item_basic.sql`
- Pattern: existing DSP `pellet_belt.lua` / `creek_maillot_+1.lua` (`math.random` not LSB `math.randomInt`)

## Skips deferred to later batches / SKIPS

See batch 1 `docs/slices/item-scripts-1/SKIPS.md` plus: `moggiebag` (LSB script has no simple giveItem mapping in analyzer).
