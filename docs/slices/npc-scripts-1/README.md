# npc-scripts-1 — city NPC dialog stubs / missing scripts

Additive Lua for San d'Oria / Bastok / Windurst / Jeuno city NPCs that exist in
`npc_list` but had empty or wrong triggers, ported from LSB `ee1f794`.

## NPCs (15)

### Troupe Valeriano members (12) — nation-flavored `showText`
| Zone | NPCs |
|------|------|
| Southern San d'Oria | Cheh_Raihah, Dahjal, Mokop-Sankop, Nalta |
| Port Bastok | Cheh_Raihah, Dahjal, Mokop-Sankop, Nalta |
| Windurst Woods | Cheh_Raihah, Dahjal, Mokop-Sankop, Nalta |

Windurst Woods Dahjal / Mokop-Sankop / Nalta previously called placeholder
`startEvent` CSIDs; replaced with LSB nation dialog.

### Other (3)
| Zone | NPC | Behavior |
|------|-----|----------|
| Port Jeuno | Gavin | `showText(GAVIN_DIALOG)` (existing TextID) |
| Windurst Walls | Kenono | item delivery (`ITEM_DELIVERY_DIALOG` + `openSendBox`) |
| Bastok Mines | Keturah | `startEvent(546, VanadielTime(), 0, 5)` |

## TextIDs
New troupe constants added to each zone `TextIDs.lua`. Numeric values =
LSB `IDs.lua` minus the zone `VALERIANO_SHOP_DIALOG` delta (46) so they sit in
the same DAT space as existing DSP TextIDs. Raw LSB ids collide with shop
dialogs on this tree (e.g. Port Bastok 7625 = `BARTHOLOMEO_DIALOG`). Claude must
verify strings against the client DAT.

## Skips (see SKIPS.md)
