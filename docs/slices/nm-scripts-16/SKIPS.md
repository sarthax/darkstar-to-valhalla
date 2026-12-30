# nm-scripts-16 skips

| Mob / pack | Why |
|------------|-----|
| xi.hunts / xi.magian | Skip hunts rule |
| BASE_DAMAGE_MULTIPLIER (Bailarin, Aiatar, Kraken) | No DSP mobmod; never change existing pool cmb rows |
| rage mixin on ZNMs | Not present in DSP; IDLE_DESPAWN only |
| Beach Monk / Heike Crab / Houu | Needs `xi.piratesChart` (absent) |
| Sacrificial Chamber Shantotto | Owned / contested across BCNM + quests-ws PRs |
| Qu'Bia pots / Sniper Pugil / Heavy Metal Crab / Pasuk / Tlugvi / card kings | Deferred (hard APIs / prior skips) |
| Father Frost modern `xi.combat.action` spikes | Ported via DSP Aqrabuamelu spike pattern + LSB power 50 |
| Holey Horror `onMobSpawnCheck` | No DSP hook |
| Riverne gobmuffin stun-hold / EFFECT_LOSE / portal pathing | Modern LSB APIs; kept standback + SUPERLINK + IDLE_DESPAWN |
| Scripts already on open VMJ/sarthax PRs | Grepped; not re-added |

## ID notes

- SUPERLINK / Father Frost PH ids from `sql/mob_spawn_points.sql` (Spell_Spitter_Spilospok `16896152`, Father_Frost `16797810`, Snow_Maiden `16797809`).
- Chainspell ability `692` from existing DSP Sarameya / Botulus Rex scripts.
- No new pool/group/spawn IDs. No SQL row edits.
