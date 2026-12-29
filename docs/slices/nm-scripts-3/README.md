# nm-scripts-3 — missing pre-Adoulin NM mob scripts (batch 3)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Gusgen_Mines/Asphyxiated_Amsel`
- `Gusgen_Mines/Burned_Bergmann`
- `Gusgen_Mines/Crushed_Krause`
- `Gusgen_Mines/Pulverized_Pfeffer`
- `Gusgen_Mines/Smothered_Schmidt`
- `Gusgen_Mines/Wounded_Wurfel`
- `Temple_of_Uggalepih/Flauros`
- `Garlaige_Citadel/Chandelier`
- `Giddeus/Zhuu_Buxu_the_Silent`
- `Giddeus/Eyy_Mon_the_Ironbreaker`
- `Fort_Ghelsba/Hundredscar_Hajwaj`
- `Davoi/Hawkeyed_Dnatbat`
- `Davoi/Poisonhand_Gnadgad`
- `Davoi/Steelbiter_Gudrud`
- `Davoi/Tigerbane_Bakdak`
- `Oldton_Movalpolos/Goblin_Wolfman`
- `Qufim_Island/Dosetsu_Tree`
- `Xarcabard/Ereshkigal`
- `Ifrits_Cauldron/Lindwurm`
- `Ifrits_Cauldron/Tyrannic_Tunnok`
- `Ifrits_Cauldron/Vouivre`
- `Den_of_Rancor/Friar_Rush`
- `Den_of_Rancor/Ogama`
- `FeiYin/Sluagh`
- `Aydeewa_Subterrane/Crystal_Eater`

## SQL rule
Pool fills live in `sql/mob_pools.sql` (no slice SQL). Shared Nyzul / SooLumatheAs pools
(267, 585, 845, 3226, 3680, 4378, 4066, 4258, 1425, 1746) are **not** updated.
Keepable fills only when still default: Chandelier 692, Flauros 1362, Dosetsu 1093,
Lindwurm 2420, Ogama 2948, Sluagh 5323, Crystal_Eater 858.

## DSP form
JobSpecialMix 2-hours, GIL/aggro/idle-despawn mobmods, TOTD despawn where LSB has it.
Skipped: hunts, Lua addImmunity, setMobPet, spell/skill-choose tables.
