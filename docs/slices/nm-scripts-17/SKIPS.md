# nm-scripts-17 skips

| Item | Why |
|------|-----|
| addImmunity / RES_RANK | Skip rule |
| BASE_DAMAGE_MULTIPLIER | No DSP mobmod; never edit existing pool rows |
| rage / puk / lycopodium family mixins | Not on main (lycopodium on open mixin PR) |
| EXP_LVL_MOD on starter mobs | No DSP mod |
| Nasus Tuning Out QM counter | Needs MobIDs |
| Caedarva Toad quest CharVar / cmb timer | Wayward Automaton not wired; no cmb mobmod |
| Para / Opo-opo Heir / Fighting Sheep / Shadow Eye | Clone spawn / BCNM power-up / setMobSkillAttack / RES_RANK-only |
| Bloody Coffin UDMG 0 during ability | Intentional full damage window (LSB); idle window uses **-75** not 0 |
| UDMG immunity elsewhere | Use **-100**, never 0 |

## ID notes

- Wind Wall ability `815` — `sql/mob_skills.sql`
- No new pool/group/spawn IDs. No SQL edits.
