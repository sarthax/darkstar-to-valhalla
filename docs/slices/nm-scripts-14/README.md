# nm-scripts-14 — missing pre-Adoulin NM scripts (batch 14)

LSB `ee1f794` ports. Exact `mob_spawn_points` names. IDs grepped across `sql/` + `sql/slices/` + open vonmichaeljohnson PRs.

**Base:** restacked on `feat/quests-ws-1` so Water Leaper / Eldhrimnir are modifications of the Annals stubs (not add/add vs upstream #232/#233/#255/#296).

## New missing scripts (19)

| Zone | Mob | Notes |
|------|-----|-------|
| The Shrine of Ru'Avitau | Genbu / Byakko (pets) | JobSpecial + AE (water/light, damage/2) |
| Bibiki Bay | Peerifool | IDLE_DESPAWN + SLEEP AE |
| Sea Serpent Grotto | Water Leaper | EXP_BONUS, STORETP; cmb 150 |
| Eldieme Necropolis | Taifun / Trombe | IDLE_DESPAWN + DEF 800 |
| Ro'Maeve | Eldhrimnir | HP_DRAIN AE; cmb 150 |
| Toraimarai Canal | Brazen Bones | Ice spikes + ice AE + DA scale |
| Ranguemont Pass | Hyakume | STORETP/DA + ~5% Curse AE |
| Western Altepa Desert | Picolaton | STORETP + wind AE |
| Horlais Peak | Derakbak / Jagidbod | JobSpecial; cmb 150 |
| Balga's Dais | Buu Xolo / Chaa Paqa / Juu Zeni / Nuu Kofu | JobSpecial (Saintly Invitation) |
| Waughroon Shrine | Onibi | JobSpecial + magic cast gate |
| Arrapago Reef | Velionis | Blaze spikes + FASTCAST steps |
| Wajaom Woodlands | Vulpangue | WIND_ABSORB + ACC/ATT steps |

## SQL (`sql/mob_pools.sql` cmbDmgMult — exclusive pools only)

| poolid | name | cmbDmgMult |
|--------|------|------------|
| 4311 | Water_Leaper | 150 |
| 1002 | Derakbak_of_Clan_Wolf | 150 |
| 1194 | Eldhrimnir | 150 |
| 2126 | Jagidbod_of_Clan_Reaper | 150 |

**Not changed (shared pools):** Hyakume (69 Aipaloovik), Brazen_Bones (1085 Doom_Soldier), Picolaton (3133 Phorusrhacos).

## Skips

See `SKIPS.md`.
