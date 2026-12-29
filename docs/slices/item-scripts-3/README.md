# fix/item-scripts-3

25 missing usable/food/enchant scripts from LSB `ee1f794`. Base: `03aa232`.

## Items

| IDs | Scripts | Notes |
|-----|---------|-------|
| 5605–5608 | sharug/azouph greens, vomp/zegham carrot | food mods from LSB |
| 5264 | bottle_of_yellow_liquid | food 30s, no mods (LSB) |
| 13173 | memento_muffler | VIT_BOOST 7 / 300s |
| 15861–15862 | deductive/enthralling brocade obi | MND/CHR +10 / 180s |
| 15864, 15868–15870 | tough/czar/pendragon/maharaja belts | VIT/VIT/DEX/AGI boosts |
| 14490 | mana_tunic | restore 30–40 MP |
| 15841–15843 | recall rings Jugner/Pashhow/Meriphataud | KI + RECALL_* teleports |
| 18402–18403 | mana_wand / high_mana_wand | ENCHANTMENT MPHEAL +2/+4, 1800s |
| 18239–18240 | healing_feather / spirit_lantern | CURE_POTENCY +15 / MATT +10 |
| 5257–5259 | blaze/revive/rebirth feather | spikes / reraise I–II 8h |
| 5354 | flask_of_walahra_water | 5% HP+MP |
| 5835 | tube_of_healing_salve_i | pet 50% HP |

## ID sources

- Effects: LSB `ee1f794` `scripts/items/<name>.lua`
- Key items: `scripts/globals/keyitems.lua` (`JUGNER_GATE_CRYSTAL` etc.)
- Teleport ids: `scripts/globals/teleports.lua` (`RECALL_JUGNER` / `RECALL_PASHH` / `RECALL_MERIPH`)
