# nm-scripts-2 — missing pre-Adoulin NM mob scripts (batch 2)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Quicksand_Caves/Antican_Consul`
- `Quicksand_Caves/Antican_Legatus`
- `Quicksand_Caves/Antican_Praetor`
- `Quicksand_Caves/Antican_Magister`
- `Quicksand_Caves/Antican_Praefectus`
- `Quicksand_Caves/Antican_Proconsul`
- `Quicksand_Caves/Antican_Tribunus`
- `Quicksand_Caves/Hastatus_XI-XII`
- `Quicksand_Caves/Proconsul_XII`
- `Quicksand_Caves/Triarius_X-XV`
- `Sea_Serpent_Grotto/Abyss_Sahagin`
- `Sea_Serpent_Grotto/Coral_Sahagin`
- `Sea_Serpent_Grotto/Ocean_Sahagin`
- `Ship_bound_for_Mhaura/Sea_Horror`
- `Ship_bound_for_Selbina/Sea_Horror`
- `Sacrarium/Balor`
- `Sacrarium/Caithleann`
- `Sacrarium/Indich`
- `Sacrarium/Lobais`
- `Sacrarium/Luaith`
- `Davoi/Purpleflash_Brukdok`
- `Arrapago_Reef/Bloody_Bones`
- `Phanauet_Channel/Stubborn_Dredvodd`
- `Castle_Zvahl_Baileys/Marquis_Andrealphus`
- `Jugner_Forest/Meteormauler_Zhagtegg`

## SQL rule
`sql/slices/nm-scripts-2/01_mob_pools_nm_scripts_2.sql` only SETs:
- `immunity` when currently **0**
- `cmbDmgMult` when currently **100** (default)

Non-default Valhalla values are left untouched (noted as KEEP comments).

## DSP form
JobSpecialMix 2-hours, GIL/aggro/idle-despawn mobmods, TOTD despawn where LSB has it.
Skipped: hunts, Lua addImmunity, setMobPet, spell/skill-choose tables.
