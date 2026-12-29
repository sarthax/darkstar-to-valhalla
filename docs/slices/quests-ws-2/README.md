# Quests WS-2 — remaining outlands weaponskill unlock quests

Ports the three remaining ≤Lv90 trial-weapon WS unlock quests from LandSandBoat `ee1f794`.

## Quests

| Quest | Log | WS unlocked (`unlock_id`) | Giver | Annals NM / qm | Skill gate |
| --- | --- | --- | --- | --- | --- |
| Cloak and Dagger | Outlands | Evisceration (2) | Jakoh Wahcondalo (Kazham) | Baronial Bat / Gustav qm1 | Dagger 230 |
| The Potential Within | Outlands | Tachi: Kasha (10) | Jaucribaix (Norg) | Kettenkaefer / Kuftal qm3 | Great Katana 250 |
| Bugi Soden | Outlands | Blade: Ku (9) | Ryoma (Norg) | Megapod Megalops / Onzozo qm1 | Katana 250 |

## ID sources

- Quest / event ids: LSB `ee1f794` `scripts/quests/outlands/{Cloak_and_Dagger,The_Potential_Within,Bugi_Soden}.lua`
- Trial weapon item ids: `sql/item_basic.sql` / `sql/item_weapon.sql` (dagger 17616, tachi 17815, kodachi 17773)
- WS `unlock_id`: `sql/weapon_skills.sql`
- Mob ids: `sql/mob_spawn_points.sql` (Baronial_Bat 17645809, KettenKaefer 17490235, Megapod_Megalops 17649861)
- qm coords / names: `sql/npc_list.sql` matched to LSB `!pos`
- KI ids: `scripts/globals/keyitems.lua`
- TextIDs (`EVISCERATION_LEARNED`, `TACHI_KASHA_LEARNED`, `BLADE_KU_LEARNED`, `SENSE_OMINOUS_PRESENCE`): LSB zone `IDs.lua` @ ee1f794, adjusted by DSP/LSB delta of nearby shared TextIDs

## SQL import

```sql
source sql/slices/quests-ws-2/01_ws_nm_positions.sql
```

## Needs in-game test

- Full trial loop for each of the three quests (skill gate → 300 WS pts → Annals NM → learn WS + chat text)
- SAM / NIN AF and Forge Your Destiny / pirate-year dialogs on Jaucribaix / Ryoma still reachable when WS quest inactive
- Zilart / Windurst mission dialogs on Jakoh still reachable
- Kettenkaefer already near qm3 — confirm pop/claim works

## Skipped

- Shoot First, Ask Questions Later — Boyahda Tree `qm1` still absent from `npc_list.sql` (Beet_Leafhopper mob exists; cannot invent NPC id)
