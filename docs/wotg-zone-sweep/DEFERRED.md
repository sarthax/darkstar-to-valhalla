# WotG [S] zones: deferred items

Written 2026-12-31. Things left undone because they need a decision, an in-game check, engine work or data
that could not be confirmed. Nothing on the WotG branches has been tested in game. The SQL was imported into
the local database on 2026-12-31.

## Items

| Item | Why it is deferred |
| --- | --- |
| Birdbanes (18767) | Its bonus is against one creature type; there is no condition for that |
| Vicious Mufflers (15013) | Absorb boosts lose 1 point per tick and are gone after 72 seconds, so a longer duration does nothing until that model changes. LSB also marks the added seconds as untested |
| Morana Pigaches (11408) | Shiva magic accuracy +6 not added |
| Pinch of Stygian Ash (19210) | Not implemented |

## Loot and steal

Nothing here was overwritten: DSP already has data and it differs from LandSandBoat.

Steal items that differ (DSP / LSB): 81 Enchanted_Bones 751 / 880; 83 Orcish_Footsoldier 749 / 751; 90 and 91
Silver_Quadav 748 / 748, 2531; 92 Gold_Quadav 2531 / 751; 92 Star_Ruby_Quadav 2531 / 751, 2531; 92
Vajra_Quadav 751, 4409 / 751; 95 Yagudo_Persecutor 656 / 748; 99 Immolatory_Pugil 864, 868 / 864; 138 Adaman
and Ancient_Quadav 748 / 2531; 138 Gold and Iron_Quadav 749 / 2531; 138 Yagudo_Sentinel_past 749 / 751; 155
Orcish_Farkiller 750 / 751. `gen_steal.py` prints the full list. Blood_Soul, Land_Pugil, Pug_Pugil and
River_Crab have no drop list to put a steal item in.

Drop lists with no item in common with LandSandBoat (after the slices are imported). Most of the Yagudo
ones look like base data that only has Bottled Pixie:

| Zone | Mob | DSP list | DSP items | LSB items |
| --- | --- | --- | --- | --- |
| La_Vaule_[S] | La_Vaule_Pugil | 2033 | shall_shell | handful_of_pugil_scales |
| Beadeaux_[S] | Ferroalloy_Quadav | 4856 | garlaige_chest_key, revival_tree_root, undead_skin | heavy_quadav_backplate, heavy_quadav_chestplate |
| West_Sarutabaruta_[S] | Savanna_Rarab | 3070 | muddy_bar_tab, rabbit_hide | slice_of_hare_meat, wild_rabbit_tail |
| Fort_Karugo-Narugo_[S] | Yagudo_Herald_past | 4237 | bottled_pixie | yagudo_feather |
| Fort_Karugo-Narugo_[S] | Yagudo_Interrogator_past | 4252 | bottled_pixie | yagudo_feather |
| Fort_Karugo-Narugo_[S] | Yagudo_Votary_past | 4314 | bottled_pixie | yagudo_kote |
| Sauromugue_Champaign_[S] | Yagudo_Missionary | 4266 | bottled_pixie, yagudo_feather | one_hundred_eight-knot_quipu, yagudo_kote |
| Castle_Oztroja_[S] | Yagudo_Conductor_past | 4227 | bottled_pixie | block_of_yagudo_glue, scroll_of_goddesss_hymnus, scroll_of_warding_round |
| Castle_Zvahl_Baileys_[S] | Yagudo_Knight_Templar | 4257 | block_of_yagudo_glue, bottled_pixie, scroll_of_warding_round | yagudo_kote |
| Castle_Zvahl_Keep_[S] | Yagudo_Conductor_past | 4228 | cuir_trousers, juji_shuriken, oztroja_chest_key, scroll_of_doton_ni, scroll_of_huton_ni, scroll_of_hyoton_ni, scroll_of_katon_ni, scroll_of_raiton_ni, scroll_of_suiton_ni | scroll_of_goddesss_hymnus, scroll_of_warding_round |
| Castle_Zvahl_Keep_[S] | Yagudo_Flagellant_past | 4237 | bottled_pixie | yagudo_feather, yagudo_kote, yagudo_osode |
| Castle_Zvahl_Keep_[S] | Yagudo_Hierogrammat | 4241 | bottled_pixie, yagudo_feather | scroll_of_aero_iii, scroll_of_aero_iv, scroll_of_aeroga_ii, scroll_of_aeroga_iii, scroll_of_tornado |
| Castle_Zvahl_Keep_[S] | Yagudo_Nokizaru | 4270 | air_spirit_pact, wool_hat, wool_slops, yagudo_feather | yagudo_kote, yagudo_osode |
| Castle_Zvahl_Keep_[S] | Yagudo_Yojimbo | 4320 | bottled_pixie, yagudo_feather | yagudo_kote, yagudo_osode |
| Garlaige_Citadel_[S] | Yagudo_Missionary | 4267 | bottled_pixie | one_hundred_eight-knot_quipu, yagudo_kote |

- Sarcopsylla uses drop list 64, which is empty.
- Grauberg Chigoe: LandSandBoat has two versions with different loot.
- NMs with no loot data anywhere: see the last table in [GAPS.md](GAPS.md).

## Status immunities

- 28 mob pools are shared with a non-[S] zone, so setting them would change other zones.
- Sleep-only immunity has no matching flag.
- Graoully and Madthrasher differ from LandSandBoat.

## Mob skills

- Soothing Aroma (2169): now added with animation 1554 from a retail capture of Raskovnik. Single target and
  range 7 are unconfirmed (LandSandBoat has no row). Check in game whether it should charm an area.
- LandSandBoat has no script for aqua_fortis, spiral_burst, call_of_the_moon_up, plenilune_embrace_up.
- Galarhigg breaths: the vulture skills 624-627 are commented out in the base data.

## Behaviour not ported

Asterion attack delay and skill list; Dee_Zelko spell tiers; Suu_Xicu pets; DraketraderZlo triple jump
(mob skill 1064); Duu_Masa first-spawn delay; elemental spirit pets; cockatrice and tauri mixins;
Lycopodium aggro (LSB always aggressive, DSP aggro 0); Beorth voidwalker; Count_Halphas adds;
initial-spawn delays.

## Spawning

- 12 scripted NMs have nothing that pops them: Scythefang_Liger, Tusked_Tigon, Hippocentaur, Simorg,
  Count_Furfur, Count_Murmur, Tartalo, Count_Halphas, Dark_Demon, Tikbalang, Khadem_Quemquoma, Wildfire.
- 37 groups have respawn or level 0 that LandSandBoat cannot fill in, mostly Beadeaux, Castle Zvahl Baileys
  and Castle Zvahl Keep beastmen and elementals.

## Data oddities to check in game

- The Drumskull group's pool is named Ashmaker_Gotblut.
- Goblin Guerrilla and Flagman share dragonfly id 17145920.
- Yagudo_Knight_Templar uses a shared pool.
- Vee_Ladu has five spawn rows (LSB has 1 plus 4 clones).

## Default dialog entries that could not be confirmed (25)

- No `npc_list` row: `qm_maw` (Batallia, Rolanberry, Sauromugue); `blank_fork` (Beaucedine, Jugner, La Vaule,
  Southern San d'Oria, Throne Room, Xarcabard); `blank_cait` (East Ronfaure); `qm_reset` (Grauberg);
  Beaucedine Charred_Firewood, Colossal_Footprint, Compressed_Snow, Regal_Pawprints_1 and 3-8; Southern
  San d'Oria Exoroche and Hauberliond; Eldieme Sarcophagus_map_quest.
- Southern San d'Oria Warmachine: event 45 is not on NPC 17105464 in the client.

## Larger pieces of work

Hunt system (absent), Dark Ixion, chocobo digging, Crystal War quests and WotG missions.
Positions cannot be checked with `!checknav` offline.
