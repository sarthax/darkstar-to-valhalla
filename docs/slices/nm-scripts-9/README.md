# nm-scripts-9 — missing pre-Adoulin NM mob scripts (batch 9)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Oldton_Movalpolos/Bugbear_Strongman`
- `Ordelles_Caves/Agar_Agar`
- `Ordelles_Caves/Bombast`
- `Ordelles_Caves/Necroplasm`
- `Outer_Horutoto_Ruins/Desmodont`
- `Pashhow_Marshlands_[S]/Nommo`
- `Quicksand_Caves/Diamond_Daig`
- `Qulun_Dome/Adaman_Quadav`
- `Qulun_Dome/Ruby_Quadav`
- `Rolanberry_Fields/Silk_Caterpillar`
- `Rolanberry_Fields_[S]/Dyinyinga`
- `Sauromugue_Champaign_[S]/Herensugue`
- `Sea_Serpent_Grotto/Sea_Hog`
- `Temple_of_Uggalepih/Yallery_Brown`
- `The_Boyahda_Tree/Beet_Leafhopper`
- `The_Boyahda_Tree/Leshonki`
- `The_Eldieme_Necropolis/Anemone`
- `The_Sanctuary_of_ZiTah/Greenman`
- `Uleguerand_Range/Bonnacon`
- `Uleguerand_Range/Stygian_Demon`
- `Vunkerl_Inlet_[S]/Gigas_Helmsman`
- `Vunkerl_Inlet_[S]/Goblin_Guerrilla`
- `West_Sarutabaruta_[S]/Belladonna`
- `West_Ronfaure/Amanita`
- `Yhoator_Jungle/Edacious_Opo-opo`

## Rules (from nm-scripts-1 kickback)
- Port every LSB `onMobSpawn` `setMod`/`addMod` and `jobSpecial.config` that DSP supports
- Never UPDATE a `mob_pools` row shared by differently-named mobs in other zones
- Only fill `immunity` when currently 0; `cmbDmgMult` when currently 100

## SQL
`sql/slices/nm-scripts-9/01_mob_pools_nm_scripts_9.sql`
