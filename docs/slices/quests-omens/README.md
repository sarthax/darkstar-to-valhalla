# Omens (Aht Urhgan 22, BLU AF2)

Port from LSB `ee1f794`. Pre-Adoulin / ≤Lv90.

## Flow
1. After **Beginnings** complete: zone + 60s (`Omens_Timer`)
2. Whitegate **Waoud** CS 710 → begin; Prog 0 → Navukgo BCNM **Omens** (1122)
3. Win BCNM → `Omens_Prog` 1; Waoud CS 712 → `SEALED_IMMORTAL_ENVELOPE` (835), Prog 2
4. **Lathuya** CS 714 → Prog 3; Aydeewa NPC **15** (id 17056406) CS 9 → Prog 4
5. Lathuya CS 716 → Magus Charuqs (15684) + title IMMORTAL_LION; sets `Transformations_Timer`

## Notes
- Immortal Flan ids/coords from LSB `navukgo_execution_chamber/mobs.yaml` (primary flan per area only).
- Aydeewa blank is Valhalla npc_list name `15` at LSB blank_omens coords (do not rename row).
- Stacked on Transformations (`cursor/quests-transformations-c11b` / #258).
- Import `sql/slices/quests-omens/01_immortal_flan_bcnm.sql` then restart map.
