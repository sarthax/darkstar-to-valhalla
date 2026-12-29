# nm-scripts-5 — missing pre-Adoulin NM mob scripts (batch 5)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Carpenters_Landing/Bullheaded_Grosvez`
- `FeiYin/Altedour_I_Tavnazia`
- `Rolanberry_Fields_[S]/Lamina`
- `Gusgen_Mines/Wandering_Ghost`
- `Ifrits_Cauldron/Bomb_Bastard`
- `Ifrits_Cauldron/Bomb_Prince`
- `Ifrits_Cauldron/Bomb_Princess`
- `Ifrits_Cauldron/Salamander`
- `Konschtat_Highlands/Bendigeit_Vran`
- `Konschtat_Highlands/Forger`
- `Kuftal_Tunnel/Kettenkaefer`
- `Lufaise_Meadows/Baumesel`
- `Mamook/Iriri_Samariri`
- `Mamook/Zizzy_Zillah`
- `Meriphataud_Mountains_[S]/Bloodlapper`
- `Newton_Movalpolos/Goblin_Collector`
- `Pashhow_Marshlands_[S]/Kinepikwa`
- `Pashhow_Marshlands_[S]/Sugaar`
- `Phomiuna_Aqueducts/Tres_Duendes`
- `Quicksand_Caves/Nussknacker`
- `RoMaeve/Nightmare_Vase`
- `Sea_Serpent_Grotto/Masan`
- `Sea_Serpent_Grotto/Pahh_the_Gullcaller`
- `Sea_Serpent_Grotto/Seww_the_Squidlimbed`
- `Jugner_Forest/Giollemitte_B_Feroun`

## SQL rule
`sql/slices/nm-scripts-5/01_mob_pools_nm_scripts_5.sql` only SETs:
- `immunity` when currently **0**
- `cmbDmgMult` when currently **100** (default)

Non-default Valhalla values are left untouched (noted as KEEP comments).

## DSP form
JobSpecialMix 2-hours, GIL/aggro/idle-despawn mobmods, TOTD despawn where LSB has it.
Skipped: hunts, Lua addImmunity, setMobPet, spell/skill-choose tables.
