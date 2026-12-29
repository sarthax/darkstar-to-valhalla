# Skips (batch 8)

- Deduped against main, `sql/slices`, open fork + upstream NPC-touching PRs (`/tmp/blocked_npc_paths.txt`).
- Den `_4g7`–`_4ga`: LSB uses zone `globals.lua` lantern helpers not present in DSP; defer with full lantern-set port.
- Den `_4ge` / `qm_hakutaku`: need sourced mob/NPC offset IDs (`RANCOR_TORCH` / Hakutaku).
- Tonasav / Pacomart: ROV teleports; no in-tree `getCurrentMission(RHAPSODIES…)` usage pattern.
- Red_Canyon.lua: duplicate of existing `RedCanyon.lua`.
- Shops, Lycopodium (missing TextIDs), Quasilumin (map-progress offsets), full quest-start NPCs (Rodeupansat / Hampu-Kampu).
- Mamook / Halvung / Mount Zhayolm / Adoulin-era zones.
