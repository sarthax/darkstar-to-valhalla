# nm-scripts-13 — missing + stub enrichment (batch 13)

LSB `ee1f794` ports. Exact spawn names. IDs grepped across `sql/` + `sql/slices/`.

## New missing scripts (10)
- Balga Divine Punishers: Cuu Doko, Zuu Xowu, Yoo Mihi, Gii Jaha + Dvorovoi (Steamed Sprouts)
- Sacrificial Amphibian Assault: Rauu, Hyohh
- Promyvion NMs: Satiator, Cerebrator, Coveter (REGAIN + respawn; empty mixin skipped)

## Stub enrichments (10)
Climbpix Highrise, Namtar, Peallaidh, Tros, Bune, Onryo, Doman, Roc, Meww the Turtlerider, Jaded Jody

Quest/regime/title death hooks preserved (Yomi Okuri, Painful Memory, Roc title, regimes).

**Deferred:** Dalham — open upstream #161 (`cursor/missions-cop-5-b181`) owns that path.

## SQL (`sql/mob_pools.sql` cmbDmgMult fills — exclusive pools only)
| poolid | name | cmbDmgMult |
|--------|------|------------|
| 741 | Climbpix_Highrise | 150 |
| 2803 | Namtar | 150 |
| 3109 | Peallaidh | 150 |
| 4041 | Tros | 150 |
| 584 | Bune | 200 |
| 2984 | Onryo | 200 |
| 1077 | Doman | 200 |
| 2647 | Meww_the_Turtlerider | 150 |
| 2123 | Jaded_Jody | 150 |

**Not changed:** Roc pool **3376** (also in `sql/slices/nyzul-investigation/mob_pools.sql`).

## ID sources
All poolids above from `sql/mob_pools.sql` / spawn→group→pool chain; exclusivity checked against spawn users; slice grep for collisions.
