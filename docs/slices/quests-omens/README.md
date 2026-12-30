# Omens (Aht Urhgan 22, BLU AF2)

Port from LSB `ee1f794`. Pre-Adoulin / ≤Lv90.

## Flow
1. After **Beginnings** complete: zone + 60s (`Omens_Timer`)
2. Whitegate **Waoud** CS 710 → begin; Prog 0 → Navukgo BCNM **Omens** (1122)
3. Win BCNM → `Omens_Prog` 1; Waoud CS 712 → `SEALED_IMMORTAL_ENVELOPE` (835), Prog 2
4. **Lathuya** CS 714 → Prog 3; Aydeewa NPC **15** (id 17056406) CS 9 → Prog 4
5. Lathuya CS 716 → Magus Charuqs (15684) + title IMMORTAL_LION; sets `Transformations_Timer`

## Notes
- Immortal Flan ids/coords from LSB `navukgo_execution_chamber/mobs.yaml` (all 18 Omens flans; 6 per area).
- Party-scale spawn matches LSB: primary at start; extras via `onBcnmEnter` (`1 + floor((n-1)/3)`, max 6).
- Extras use bcnm condition `0` (not auto-spawn / not win-req). Valhalla DSP softlocks if unspawned mobs carry `CONDITION_WIN_REQUIREMENT` (`allEnemiesDefeated` never clears). Win therefore keys off the primary; extras still spawn/despawn with the BCNM.
- `Immortal_Flan.lua` matches LSB SIGHT_RANGE / magic-cast gate / REGAIN (no `MOBMOD_BASE_DAMAGE_MULTIPLIER` in Valhalla).
- Aydeewa blank is Valhalla npc_list name `15` at LSB blank_omens coords (do not rename row).
- Stacked on Transformations (`cursor/quests-transformations-c11b` / #258).
- Import `sql/slices/quests-omens/01_immortal_flan_bcnm.sql` then restart map.
