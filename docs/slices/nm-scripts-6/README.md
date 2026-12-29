# nm-scripts-6 — missing pre-Adoulin NM mob scripts (batch 6)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Temple_of_Uggalepih/Cook_Fulberry`
- `Temple_of_Uggalepih/Cook_Minberry`
- `Temple_of_Uggalepih/Cook_Nalberry`
- `Temple_of_Uggalepih/Cook_Solberry`
- `Temple_of_Uggalepih/Death_from_Above`
- `Temple_of_Uggalepih/Sacrificial_Goblet`
- `The_Boyahda_Tree/Aquarius`
- `The_Boyahda_Tree/Unut`
- `The_Eldieme_Necropolis/Dog_Guardian`
- `The_Eldieme_Necropolis/Owl_Guardian`
- `The_Eldieme_Necropolis/Skull_of_Envy`
- `The_Eldieme_Necropolis/Skull_of_Gluttony`
- `The_Eldieme_Necropolis/Skull_of_Greed`
- `The_Eldieme_Necropolis/Skull_of_Lust`
- `The_Eldieme_Necropolis/Skull_of_Pride`
- `The_Eldieme_Necropolis/Skull_of_Sloth`
- `The_Eldieme_Necropolis/Skull_of_Wrath`
- `Grauberg_[S]/Sarcopsylla`
- `Grauberg_[S]/Scitalis`
- `Rolanberry_Fields_[S]/Delicieuse_Delphine`
- `The_Boyahda_Tree/Ellyllon`
- `Lower_Delkfutts_Tower/Eurymedon`
- `Middle_Delkfutts_Tower/Ophion`
- `The_Sanctuary_of_ZiTah/Elusive_Edwin`
- `Toraimarai_Canal/Hinge_Oil`

## SQL rule
`sql/slices/nm-scripts-6/01_mob_pools_nm_scripts_6.sql` only SETs:
- `immunity` when currently **0**
- `cmbDmgMult` when currently **100** (default)

Non-default Valhalla values are left untouched (noted as KEEP comments).

## DSP form
JobSpecialMix 2-hours, GIL/aggro/idle-despawn mobmods, TOTD despawn where LSB has it.
Skipped: hunts, Lua addImmunity, setMobPet, spell/skill-choose tables.
