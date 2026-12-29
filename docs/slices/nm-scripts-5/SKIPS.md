# Skips — nm-scripts-5

- Prior batch NMs (nm-scripts-1)
- HARD lottery/HQ (Orcish Overlord, Elel DisallowRespawn chains, etc.)
- Open upstream #119–#203 mob script paths
- Working DSP NM scripts (untouched)
- setMobPet / callPets / ferry board logic / rotz bodyguards

## Deferred for merge-tree vs open upstream PRs
- **KettenKaefer.lua**: owned by upstream #15 / #128 (`ws_quest` Annals callback). EXP_BONUS -100 deferred until that lands; do not add a competing script file.
- **Konschtat Zone.lua onGameHour**: Haty handler is upstream #101. Bendigeit kept on evening spawntype (2) + onMobRoam gate instead of stacking #101 for a shared onGameHour.
