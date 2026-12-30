# Embers of His Past (Aht Urhgan 48)

Port from LSB `ee1f794`. Pre-Adoulin / ≤Lv90. Requires **Soothing Waters** completed (fork #228 / upstream #312).

## Flow
1. Whitegate **Fari-Wari** 916 → accept, warp Wajaom CS 16→17 → Prog 3
2. Mount Zhayolm **SprightlyFoots** (night) CS 15 → Prog 4
3. **WitheredPetals** (night) CS 16 → Prog 5, warp Whitegate
4. Fari trade Hydrangea (2729) CS 918 → Wajaom CS 18→19 (item returned) → Prog 8
5. WitheredPetals trade Hydrangea (night) CS 17→18 → Prog 9
6. Fari 920 → gold piece + title + standing; after zone, 921 → Mercenary Camp Entry Slip

## Notes
- Script files match `sql/npc_list.sql` names (`SprightlyFoots`, `WitheredPetals`).
- Wajaom `onZoneIn` Embers CSIDs run before the 0,0,0 default reposition.
