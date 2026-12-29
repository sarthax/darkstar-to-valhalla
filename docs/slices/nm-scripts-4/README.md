# nm-scripts-4 — missing pre-Adoulin NM mob scripts (batch 4)

25 missing/stub NM scripts from LSB `ee1f794`.

## NMs
- `Arrapago_Reef/Lamie_No9`
- `Castle_Oztroja_[S]/Aa_Xalmo_the_Savage`
- `Castle_Oztroja_[S]/Asterion`
- `Castle_Oztroja_[S]/Dee_Zelko_the_Esoteric`
- `Castle_Oztroja_[S]/Duu_Masa_the_Onecut`
- `Castle_Oztroja_[S]/Fleshgnasher`
- `Castle_Oztroja_[S]/Loo_Kutto_the_Pensive`
- `Castle_Oztroja_[S]/Maa_Illmu_the_Bestower`
- `Castle_Oztroja_[S]/Marquis_Forneus`
- `Castle_Oztroja_[S]/Suu_Xicu_the_Cantabile`
- `Castle_Oztroja_[S]/Vee_Ladu_the_Titterer`
- `Castle_Zvahl_Baileys/Likho`
- `East_Ronfaure_[S]/Melusine`
- `East_Ronfaure_[S]/Myradrosh`
- `Fort_Karugo-Narugo_[S]/Emela-ntouka`
- `La_Vaule_[S]/Cogtooth_Skagnogg`
- `La_Vaule_[S]/Coinbiter_Cjaknokk`
- `La_Vaule_[S]/Falsespinner_Bhudbrodd`
- `La_Vaule_[S]/Feeblescheme_Bhogbigg`
- `Manaclipper/Zoredonite`
- `Monastic_Cavern/Orcish_Hexspinner`
- `Sauromugue_Champaign_[S]/Coquecigrue`
- `Sauromugue_Champaign_[S]/Hyakinthos`
- `Silver_Sea_route_to_Al_Zahbi/Almighty_Apkallu`
- `Silver_Sea_route_to_Nashmau/Proteus`

## SQL rule
`sql/slices/nm-scripts-4/01_mob_pools_nm_scripts_4.sql` only SETs:
- `immunity` when currently **0**
- `cmbDmgMult` when currently **100** (default)

Non-default Valhalla values are left untouched (noted as KEEP comments).

## DSP form
JobSpecialMix 2-hours, GIL/aggro/idle-despawn mobmods, TOTD despawn where LSB has it.
Skipped: hunts, Lua addImmunity, setMobPet, spell/skill-choose tables.
