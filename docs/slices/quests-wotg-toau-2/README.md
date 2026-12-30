# quests-wotg-toau-2 (trimmed)

Ports four ≤Lv90 ToAU / WotG side quests from LSB `ee1f794`.

**Depends on both:**
- upstream **#319** / fork **#237** (`cursor/quests-die-is-cast-c11b`) — PR base / stack parent
- fork **#190** (`cursor/quests-wotg-toau-4-c11b` / Led Astray) — merged into this tip so `Aht_Urhgan_Whitegate/Zone.lua` carries Led Astray regions 7–8 + CS 809/813 **and** Such Sweet `onZoneIn` CS 956

## Quests kept

| Quest | Log | Giver / key NPCs |
| --- | --- | --- |
| The Fumbling Friar | Crystal War 22 | Fondactiont (Garlaige [S]); Grauberg [S] `???` |
| What Friends Are For | Aht Urhgan 19 | Aydeewa region 2 + `qm9`; Tsetseroon (Nashmau) |
| Such Sweet Sorrow | Aht Urhgan 13 | Dabhuh; Whitegate/Caedarva `onZoneIn` warp CS 582→29→956 |
| A Taste of Honey | Aht Urhgan 12 | Qutiba/Ulamaal/Fochacha; Wajaom `Pephredo_Hive` |

## Dropped from this PR (owned elsewhere)

| Quest | Owner |
| --- | --- |
| Dawn of Delectability | fork **#277** (upstreaming) |
| Cook-a-roon, Arts and Crafts, Rock Bottom, Hammering Hearts, Flipside, Lost in Translocation, Message on the Winds, Weekly Adventurer | upstream **#319** / fork **#118** (base) |
| Led Astray | fork **#190** (merged dependency; not authored here) |

## ID sources

- Events / flow → LSB `ee1f794`
- NPC ids / coords / names → `sql/npc_list.sql`
- Items / key items → `sql/item_basic.sql`, `scripts/globals/keyitems.lua`

## SQL import steps

n/a
