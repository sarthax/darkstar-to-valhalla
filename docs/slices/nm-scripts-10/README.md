# nm-scripts-10 — missing pre-Adoulin NM mob scripts (batch 10)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Alzadaal_Undersea_Ruins/Boompadu`
- `Batallia_Downs_[S]/La_Velue`
- `Beaucedine_Glacier_[S]/Amphiptere`
- `Bibiki_Bay/Intulo`
- `Bibiki_Bay/Serra`
- `Bostaunieux_Oubliette/Manes`
- `Carpenters_Landing/Hercules_Beetle`
- `Crawlers_Nest_[S]/Abatwa`
- `Crawlers_Nest_[S]/Lugh`
- `East_Ronfaure_[S]/Skogs_Fru`
- `Eastern_Altepa_Desert/Sabotender`
- `Fort_Karugo-Narugo_[S]/Ratatoskr`
- `Garlaige_Citadel_[S]/Buarainech`
- `Garlaige_Citadel_[S]/Elatha`
- `Halvung/Flammeri`
- `Inner_Horutoto_Ruins/Maltha`
- `Jugner_Forest/Panzer_Percival`
- `Jugner_Forest_[S]/Vulkodlac`
- `King_Ranperres_Tomb/Ankou`
- `La_Vaule_[S]/Agrios`
- `La_Vaule_[S]/Shatterskull_Mippdapp`
- `Mamook/Mamool_Ja`
- `Manaclipper/Cyclopean_Conch`
- `Manaclipper/Harajnite`
- `Meriphataud_Mountains_[S]/Muq_Shabeel`

## Rules (from nm-scripts-1 kickback)
- Port every LSB `onMobSpawn` `setMod`/`addMod` and `jobSpecial.config` that DSP supports
- Never UPDATE a `mob_pools` row shared by differently-named mobs in other zones
- Only fill `immunity` when currently 0; `cmbDmgMult` when currently 100

## SQL
`sql/slices/nm-scripts-10/01_mob_pools_nm_scripts_10.sql`
