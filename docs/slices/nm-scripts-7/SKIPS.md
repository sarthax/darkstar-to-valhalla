# Skips — nm-scripts-7

- Prior nm-scripts-1..6
- HARD lottery/HQ (DisallowRespawn / PH chains)
- Open upstream #119–#203 mob script paths
- Mimics and other heavily shared multi-name pools
- Working DSP NM scripts
- setMobPet / spell-choose / unsupported RES_RANK

## Deferred for merge-tree vs open upstream PRs
- **Bodach.lua / Stolas.lua**: Annals/`ws_quest` owned by upstream #15. EXP_BONUS deferred.
- **red_dragon.lua**: included identical to upstream #140 so Graoully mixin resolves without stacking mixin history.
- **Graoully.lua**: owned by upstream #140 (red_dragon mixin). Plague ADD_EFFECT deferred until #140 merges; then combine on that script.
