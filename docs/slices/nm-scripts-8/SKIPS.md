# Skips — nm-scripts-8

- Prior nm-scripts-1..7
- HARD lottery/HQ (DisallowRespawn / PH chains)
- Open upstream #119–#203 mob script paths
- Mimics and other heavily shared multi-name pools
- Working DSP NM scripts
- setMobPet / spell-choose / unsupported RES_RANK

## Deferred for merge-tree vs open upstream PRs
- **Mokumokuren.lua**: Annals/`ws_quest` owned by upstream #15. EXP_BONUS -100 deferred; no competing script file.

## Deferred: Galarhigg onMobWeaponSkill Vulture absorbs
File `Galarhigg.lua` matches upstream #113 stub so merge-tree add/add is clean.
After #113 merges, restore LSB Vulture absorb/follow-up from the enhanced script
(saved in agent history / prior commits `onMobWeaponSkill` for skills 624–627).
Skill list **9008** and `vulture_1..4` scripts remain enabled on this branch.
