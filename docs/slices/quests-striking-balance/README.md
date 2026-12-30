# Striking a Balance (Aht Urhgan 63)

Port from LSB `ee1f794`. Pre-Adoulin / ≤Lv90.

## Flow
1. Whitegate **Wazyih** 684 → **Saliyahf** 686 begins quest
2. Wazyih 688 → Prog 1; region **9** CS 690 → Prog 2
3. Wazyih 691 → Prog 3; Saliyahf reminders 692/693
4. Al Zahbi **blank_striking_a_balance** → `MUNAHDAS_PACKAGE` (805); NPC `setPos` via LSB positionTable
5. Zone into Whitegate CS 695 → Prog 5 (package removed)
6. Saliyahf 696 → 3× Imperial Bronze Piece (2184)

## Notes
- Region 9 cuboid from LSB Whitegate `Zone.lua`.
- Al Zahbi NPC id `16974404` + coords `-42.600,0,8.942` from LSB `data/zones/al_zahbi/npcs.yaml` (absent from Valhalla `npc_list` until slice import).
- Stacked on Prankster (#246). Zone.lua hunks after region/[2] and before TOAU zone-ins for merge-clean anchors.
