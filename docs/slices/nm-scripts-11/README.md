# nm-scripts-11 — missing pre-Adoulin NM mob scripts (batch 11)

21 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Misareaux_Coast/Odqan`
- `Oldton_Movalpolos/Bugbear_Muscleman`
- `Pashhow_Marshlands/Bloodpool_Vorax`
- `Promyvion-Dem/Stray`
- `Promyvion-Holla/Stray`
- `Promyvion-Mea/Stray`
- `Promyvion-Vahzl/Stray`
- `Qufim_Island/Trickster_Kinetix`
- `Rolanberry_Fields/Black_Triple_Stars`
- `Sauromugue_Champaign_[S]/Balam-Quitz`
- `South_Gustaberg/Leaping_Lizzy`
- `Tahrongi_Canyon/Serpopard_Ishtar`
- `Tahrongi_Canyon/Yara_Ma_Yha_Who`
- `The_Ashu_Talif/Swiftwinged_Gekko`
- `The_Ashu_Talif/Watch_Imp`
- `The_Eldieme_Necropolis_[S]/Laelaps`
- `The_Sanctuary_of_ZiTah/Keeper_of_Halidom`
- `Vunkerl_Inlet_[S]/Warabouc`
- `West_Sarutabaruta_[S]/Jeduah`
- `Konschtat_Highlands/Tremor_Ram`
- `Mamook/Devout_Radol_Ja`

## Rules (from nm-scripts-1 kickback)
- Port every LSB `onMobSpawn` `setMod`/`addMod` and `jobSpecial.config` that DSP supports
- Never UPDATE a `mob_pools` row shared by differently-named mobs in other zones
- Only fill `immunity` when currently 0; `cmbDmgMult` when currently 100

## SQL
`sql/slices/nm-scripts-11/01_mob_pools_nm_scripts_11.sql`
