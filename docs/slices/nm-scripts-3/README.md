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
`sql/slices/nm-scripts-3/01_mob_pools_nm_scripts_3.sql` only SETs:
- `immunity` when currently **0**
- `cmbDmgMult` when currently **100** (default)

Non-default Valhalla values are left untouched (noted as KEEP comments).

## DSP form
JobSpecialMix 2-hours, GIL/aggro/idle-despawn mobmods, TOTD despawn where LSB has it.
Skipped: hunts, Lua addImmunity, setMobPet, spell/skill-choose tables.
