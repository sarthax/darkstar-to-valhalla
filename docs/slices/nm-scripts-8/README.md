# nm-scripts-8 — missing pre-Adoulin NM mob scripts (batch 8)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Den_of_Rancor/Mokumokuren`
- `Fort_Karugo-Narugo_[S]/Kirtimukha`
- `Ghelsba_Outpost/Fodderchief_Vokdek`
- `Ghelsba_Outpost/Strongarm_Zodvad`
- `Ghelsba_Outpost/Sureshot_Snatgat`
- `Gusgen_Mines/Juggler_Hecatomb`
- `Gusgen_Mines/Pudding`
- `Halvung/Achamoth`
- `Halvung/Dextrose`
- `Halvung/Dorgerwor_the_Astute`
- `Halvung/Reacton`
- `Inner_Horutoto_Ruins/Slendlix_Spindlethumb`
- `Jugner_Forest_[S]/Fingerfilcher_Dradzad`
- `Korroloka_Tunnel/Jammer_Leech`
- `La_Vaule_[S]/Ashmaker_Gotblut`
- `La_Vaule_[S]/Galarhigg`
- `La_Vaule_[S]/Hawkeyed_Dnatbat`
- `Lufaise_Meadows/Flockbock`
- `Lufaise_Meadows/Megalobugard`
- `Mamook/Dragonscaled_Bugaal_Ja`
- `Meriphataud_Mountains/Chonchon`
- `Misareaux_Coast/Ziphius`
- `Mount_Zhayolm/Chary_Apkallu`
- `Newton_Movalpolos/Swashstox_Beadblinker`
- `North_Gustaberg_[S]/Gloomanita`

## Rules (from nm-scripts-1 kickback)
- Port every LSB `onMobSpawn` `setMod`/`addMod` and `jobSpecial.config` that DSP supports
- Never UPDATE a `mob_pools` row shared by differently-named mobs in other zones
- Only fill `immunity` when currently 0; `cmbDmgMult` when currently 100

## SQL
`sql/slices/nm-scripts-8/01_mob_pools_nm_scripts_8.sql`
