# Skips — nm-scripts-1

## Not in this batch
- Dynamis named NMs / Vanguard pet handlers (large; separate batch)
- WotG [S] castle NMs with incomplete level/pool data
- BCNM / battlefield / Maat / remnants (open upstream or out of scope)
- Scripts already working in DSP (do not touch)
- Paths in open upstream PRs #119–#203 (`/tmp/upstream_mob_scripts.txt`)
- `xi.hunts.checkHunt` (no hunts module)
- `addImmunity` Lua (DB-only); TERROR/PETRIFY/PLAGUE have no DSP IMMUNITY bits
- `BASE_DAMAGE_MULTIPLIER` mobmod (mapped to `cmbDmgMult` SQL instead)
- `MOD_*_RES_RANK`, `SONG_SPELLCASTING_TIME` (no DSP MOD)
- Chocobo / pathing / Trust / RoE / Abyssea-only helper NMs
- Hazhalm Testing Grounds, Mine Shaft 2716 battlefield NMs
- Orcish Overlord lottery HQ pop (needs MobIDs + zone text)
