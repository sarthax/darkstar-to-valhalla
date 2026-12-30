# quests-wotg-toau-2 (trimmed)

Ports four ≤Lv90 ToAU / WotG side quests from LSB `ee1f794`.

**Restacked on upstream #319 / fork `cursor/quests-die-is-cast-c11b`** so `Qutiba.lua` and `quests.lua` extend that tip with **zero textual conflict** against #319, #234, and fork #118 (those are ancestors of #319). `Mhasbaf.lua` is untouched (#319 Arts lines kept).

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
| Cook-a-roon, Arts and Crafts, Rock Bottom, Hammering Hearts, Flipside, Lost in Translocation, Message on the Winds, Weekly Adventurer | upstream **#319** / fork **#118** (base of this branch) |

Qutiba: #319 Arts 514 block kept verbatim; Taste of Honey sits below Arts.

## ID sources

- Events / flow → LSB `ee1f794`
- NPC ids / coords / names → `sql/npc_list.sql`
- Items / key items → `sql/item_basic.sql`, `scripts/globals/keyitems.lua`

## SQL import steps

n/a
