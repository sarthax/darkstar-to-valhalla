# nm-scripts-7 — missing pre-Adoulin NM mob scripts (batch 7)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Upper_Delkfutts_Tower/Ixtab`
- `Upper_Delkfutts_Tower/Enkelados`
- `Upper_Delkfutts_Tower/Mimas`
- `Upper_Delkfutts_Tower/Porphyrion`
- `VeLugannon_Palace/Steam_Cleaner`
- `Vunkerl_Inlet_[S]/Pallas`
- `Xarcabard_[S]/Graoully`
- `Yuhtunga_Jungle/Mischievous_Micholas`
- `Castle_Oztroja/Odontotyrannus`
- `Crawlers_Nest/Dreadbug`
- `Davoi/Dirtyhanded_Gochakzuk`
- `La_Theine_Plateau/Slumbering_Samwell`
- `La_Vaule_[S]/Draketrader_Zlodgodd`
- `Xarcabard_[S]/Zirnitra`
- `Alzadaal_Undersea_Ruins/Cookieduster_Lipiroon`
- `Arrapago_Reef/Bukki`
- `Arrapago_Reef/Nuhn`
- `Aydeewa_Subterrane/Lizardtrap`
- `Beaucedine_Glacier_[S]/Gigas_Flesher`
- `Bibiki_Bay/Hobgoblin_Animalier`
- `Bostaunieux_Oubliette/Arioch`
- `Bostaunieux_Oubliette/Bodach`
- `Cape_Teriggan/Stolas`
- `Castle_Oztroja_[S]/Zhuu_Buxu_the_Silent`
- `Dangruf_Wadi/Chocoboleech`

## Rules (from nm-scripts-1 kickback)
- Port every LSB `onMobSpawn` `setMod`/`addMod` and `jobSpecial.config` that DSP supports
- Never UPDATE a `mob_pools` row shared by differently-named mobs in other zones
- Only fill `immunity` when currently 0; `cmbDmgMult` when currently 100

## SQL
`sql/slices/nm-scripts-7/01_mob_pools_nm_scripts_7.sql`
