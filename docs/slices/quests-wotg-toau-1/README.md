# quests-wotg-toau-1

Ports eight ≤Lv90 ToAU / WotG side quests from LandSandBoat `ee1f794` into DSP `onTrigger`/`onEventFinish` NPC scripts. Additive only; existing dialogs on shared NPCs keep priority.

## Quests

| Quest | Log | Giver / key NPCs |
| --- | --- | --- |
| Cook-a-roon | Aht Urhgan 15 | Ququroon (Nashmau) |
| Arts and Crafts | Aht Urhgan 1 | Hadahda + 7 Whitegate talk NPCs |
| Rock Bottom | Aht Urhgan 20 | Mount Zhayolm `11` (blank ???) |
| Hammering Hearts | Crystal War 14 | ScarredShark (Bastok Markets [S]) |
| The Flipside of Things | Crystal War 11 | Rarcasmeault + `_qm2` (Garlaige [S]) |
| Lost in Translocation | Crystal War 0 | Thorben; Erik / Gravestone / Sarcophagus (Eldieme [S]) |
| Message on the Winds | Crystal War 1 | Romualdo (Metalworks + Batallia [S]); Childerich + qm3 (Grauberg [S]) |
| The Weekly Adventurer | Crystal War 2 | NaikoPaneiko (Crawlers’ Nest [S]); RakulaMotakula (Rolanberry [S]) |

## ID sources

- Events / flow → LSB `ee1f794` quest scripts under `scripts/quests/ahtUrhgan/` and `scripts/quests/crystalWar/`
- NPC ids / coords / script names → `sql/npc_list.sql` (name drives Lua lookup; e.g. `ScarredShark`, `11`, `NaikoPaneiko`, `RakulaMotakula`)
- Items → `sql/item_basic.sql` (fish 5453–5456 / 5136, Sutlac 5577, Imperial Bronze 2184, picks 605 / 16651 / 16670, Quadav plates 2504–2505, Trainee Hammer 18855, Smart Grenade 19202)
- Key items → `scripts/globals/keyitems.lua` (maps 1860 / 1879 / 1881 / 1883, Firepower Case 949, map pieces 912–914, Scoop linkpearl 948)
- Title WINDTALKER → `scripts/globals/titles.lua` (539)
- `NOTHING_HAPPENS` Mount Zhayolm → existing `TextIDs.lua` (7461)
- Eldieme Sarcophagus map piece only on npc id `17494718` (second `Sarcophagus` shares script name)

## SQL import steps

None. No SQL slice required for this batch.

## Local test checklist

- [ ] Cook-a-roon: start 241 → trade five fish → complete; Rat Race fish trade at prog 4 still wins; completed repeat trade can award stew
- [ ] Arts and Crafts: talk all seven NPCs → Sutlac → trade back → Imperial Bronze; Vanishing Act / Got It All dialogs still fire first
- [ ] Rock Bottom: event 7 → trade pickaxe → zone → trade mythril pick → map or 2000 gil
- [ ] Hammering Hearts: accept (option 0) → trade plates → zone → Trainee Hammer
- [ ] Flipside: accept → `_qm2` Firepower Case → turn-in → map + gil/exp
- [ ] Lost in Translocation: collect three map pieces → Thorben turn-in → Grauberg map
- [ ] Message on the Winds: Metalworks 952 → Batallia Romualdo → Childerich/qm3 chain → Smart Grenade; Stamp Hunt still first on Metalworks Romualdo
- [ ] Weekly Adventurer: Naiko → quiz on Rakula (answers 4-4-5) → Fort Karugo-Narugo map

## Skipped (this batch)

| Quest | Reason |
| --- | --- |
| Such Sweet Sorrow | Needs Whitegate/Caedarva `onZoneIn` warp CS chain |
| A Taste of Honey / Give Peace / What Friends | Extra qm/hive/trigger-area work |
| Get the Picture | Heavy multi-zone weather camera |
| Omens / Transformations / Against All Odds | Missing BCNM / instance scripts |
| Healing Herbs / Finding Faults / Seeing Blood Red | No LSB quest script at ee1f794 |
