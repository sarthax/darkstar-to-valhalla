# Quests WS-1 — weaponskill unlock (trial weapon) quests

Ports 10 missing weaponskill unlock quests from LandSandBoat `ee1f794` into DSP `onTrigger`/`onEventFinish` NPC scripts.

## Quests

| Quest | Log | WS unlocked (`unlock_id`) | Giver | Annals NM / qm |
| --- | --- | --- | --- | --- |
| Methods Create Madness | San d'Oria | Impulse Drive (8) | Balasiel | Water Leaper / Sea Serpent Grotto qm1 |
| Souls in Shadow | San d'Oria | Spiral Hell (7) | Novalmauge | Mokumokuren / Den of Rancor qm2 |
| Old Wounds | San d'Oria | Savage Blade (3) | Curilla | Girtablulu / Quicksand Caves qm3 |
| Axe the Competition | Jeuno | Decimation (5) | Brutus | Yallery Brown / Uggalepih qm9 |
| The Weight of Your Limits | Bastok | Steel Cyclone (6) | Iron Eater | Greenman / Zi'Tah qm1 |
| Inheritance | Bastok | Ground Strike (4) | Gumbah | Maharaja / Western Altepa qm1 |
| The Walls of Your Mind | Bastok | Asuran Fists (1) | Oggbi | Bodach / Bostaunieux qm1 |
| From Saplings Grow | Windurst | Empyreal Arrow (13) | Perih Vashai | Stolas / Cape Teriggan qm1 |
| Orastery Woes | Windurst | Black Halo (11) | Kuroido-Moido | Eldhrimnir / RoMaeve qm1 |
| Blood and Glory | Windurst | Retribution (12) | Shantotto | Cailleach Bheur / Ifrit's Cauldron qm3 |

## ID sources

- Quest / KI / item / event ids: LSB `ee1f794` quest scripts under `scripts/quests/{sandoria,bastok,jeuno,windurst}/`
- Trial weapon item ids: `sql/item_basic.sql` / `sql/item_weapon.sql`
- WS `unlock_id`: `sql/weapon_skills.sql`
- Mob ids: `sql/mob_spawn_points.sql`
- qm coords / names: `sql/npc_list.sql` (matched to LSB `!pos` headers)
- KI ids: `scripts/globals/keyitems.lua` (`WEAPON_TRAINING_GUIDE`, `MAP_TO_THE_ANNALS_OF_TRUTH`, `ANNALS_OF_TRUTH`)
- `NOTHING_OUT_OF_ORDINARY` for Den of Rancor / Bostaunieux: KEYITEM+9 relative layout matching sibling zones in this tree with the same ITEM/KI block
- `SENSE_OMINOUS_PRESENCE` / `*_LEARNED` TextIDs: LSB `scripts/zones/<zone>/IDs.lua` @ ee1f794, adjusted by DSP/LSB delta of nearby shared TextIDs (see commit message / PR)

## SQL import

```sql
source sql/slices/quests-ws-1/01_ws_nm_positions.sql
```

Sets non-zero spawn coords for Annals NMs that previously sat at (0,0,0), using the matching ??? positions from `npc_list.sql`.

## Needs in-game test

- Start each quest at skill 240+ with the matching weapon skill; confirm trial weapon + Weapon Training Guide.
- Accrue 300 WS points on the trial weapon; trade back; receive Map to the Annals of Truth.
- Pop and kill the Annals NM at the ???; receive Annals of Truth; turn in; learn the WS.
- Confirm learned-WS and ominous-presence chat text (TextIDs sourced from LSB IDs.lua with DSP delta).
- Confirm only one trial quest can run at a time (Weapon Training Guide gate).
- Mission / existing AF dialog on shared NPCs (Balasiel, Brutus, Iron Eater, Shantotto, etc.) still reachable.

## Skipped in this branch

- Shoot First, Ask Questions Later — Boyahda Tree `qm1` missing from `npc_list.sql` (cannot invent NPC id).
- Cloak and Dagger / The Potential Within / Bugi Soden — deferred to a later outlands WS batch.
- Learned-WS / `SENSE_OMINOUS_PRESENCE` TextIDs — now sourced from LSB `ee1f794` zone `IDs.lua`, adjusted by the DSP↔LSB delta of nearby shared TextIDs (Boyahda `OMINOUS_PRESENCE=7390` validates the mid-zone −28 pattern).
