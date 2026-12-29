# nm-scripts-1 — missing pre-Adoulin NM mob scripts (batch 1)

25 missing outdoor/dungeon NM scripts ported from LSB `ee1f794` into DSP form.

## Behavior covered
| Feature | Approach |
|---------|----------|
| 2-hour / job special | `JobSpecialMix` (`scripts/mixins/job_special.lua`) — not LSB `mixins={}` auto-apply |
| Immunities | `mob_pools.immunity` SQL (DSP has no Lua `addImmunity`) |
| Damage mult | LSB `BASE_DAMAGE_MULTIPLIER` → `mob_pools.cmbDmgMult` |
| Gil / aggro / idle despawn | `MOBMOD_GIL_*`, `MOBMOD_ALWAYS_AGGRO`, `MOBMOD_IDLE_DESPAWN` |
| Despawn timers | `setRespawnTime` / Haty night+full-moon roam despawn + `UpdateNMSpawnPoint` |
| Titles | none on these LSB scripts (hunts-only); skipped |
| Lottery / PH | not on these 25 (no `phList` / `updateNMSpawnPoint` lottery in LSB sources used) |

## NMs (25)
**Sea Serpent Grotto (10):** Denn, Fyuu, Qull, Yarr, Novv, Mouu, Voll, Worr, Wuur, Zuug  
**Delkfutt (7):** Epialtes, Hippolytos, Eurytos, Ogygos, Polybotes, Rhoikos, Rhoitos  
**Other (8):** Centurio X-I, Huu Xalmo the Savage, Haty, Foreseer Oramix, Bonze Marberry, Cwn Cyrff, Oni Carcass, Ancient Goobbue

## SQL
Import `sql/slices/nm-scripts-1/01_mob_pools_nm_scripts_1.sql` then restart map (or re-cache pools).

## Notes
- RNG Delkfutt NMs (Eurytos, Rhoikos): no JobSpecialMix (EES not ported in mixin).
- Ancient Goobbue: LSB custom Hundred Fists loop → JobSpecialMix (MNK).
- Bonze Marberry: tonberry family mixin not present in DSP — job special only.
- Haty full moon: `VanadielMoonPhase() >= 90` stand-in for LSB `moonCycle.FULL_MOON`.
