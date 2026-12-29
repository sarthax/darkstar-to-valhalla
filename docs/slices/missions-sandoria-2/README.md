# missions-sandoria-2 — San d'Oria mid-rank finishability (1-1 through 5-2)

Fill-gaps only vs LSB `ee1f794`. Does **not** rewrite Valhalla ladders or reuse
existing `MissionStatus` values for additive steps.

Skips files owned by closed-but-branched `feat/missions-sandoria-1` (high-rank
6–10) and open mission PRs (`FeiYin/Zone.lua` on Windurst-3, etc.).

## Changes

| File | Fix |
|------|-----|
| `Waughroon_Shrine/bcnms/rank_2_mission.lua` | Require `missions` + `keyitems` so Journey Abroad Bastok2 KINDRED_CREST grant works |
| `Balgas_Dais/bcnms/rank_2_mission.lua` | Require `missions` (parity with other rank-2 BCNMs) |
| `Ghelsba_Outpost/bcnms/save_the_children.lua` | Drop `option == 0` gate on win CS (soft-lock) |
| `Ghelsba_Outpost/npcs/Hut_Door.lua` | Only set MissionStatus 4 on Save the Children status 3 |
| `King_Ranperres_Tomb/npcs/Tombstone.lua` | Skip Bat Hunt tomb CS on repeat (use Bat Fang trade) |
| `Metalworks/npcs/Pius.lua` | Parentheses on Journey Abroad status gates |
| `Metalworks/npcs/Savae_E_Paleade.lua` | Set MissionStatus 11 on KINDRED_REPORT (match Mourices) |
| `RuLude_Gardens/npcs/Nelcabrit.lua` | Magicite mid dialogs use `MAGICITE_SAN_D_ORIA` (not Bastok) |
| `Davoi/npcs/Quemaricond.lua` | Do not re-grant Royal Knights' Report KI |

## Skipped (owned elsewhere)

- Gate NPCs / Halver / `_6h0` / `missions.lua` / Northern Zone — sandoria-1 high-rank branch
- `FeiYin/Zone.lua` — open Windurst-3 (#129)
- `Curilla.lua` — open WS quests (#6)
