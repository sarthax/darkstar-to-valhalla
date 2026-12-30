# nm-scripts-15 skips

| Mob / pack | Why |
|------------|-----|
| xi.hunts / xi.magian on all hunt NMs | Skip hunts rule |
| Centipedal `MOVE_SPEED_STACKABLE` | Mapped to `MOD_MOVE` |
| **Anansi.lua** | Dropped — add/add with upstream #148; do not change existing pool 117 |
| Anansi son spawn timers / spell-choose / immunities | Unsupported / skip |
| Armed Gears random elemental absorb todo | LSB TODO; not inventing |
| Qu'Bia elemental pots | Engage-despawn + spell-choose pack deferred |
| Sniper Pugil | `setMobSkillAttack` / shared-hate helpers deferred |
| Heavy Metal Crab | `RECEIVED_DAMAGE_CAP` not in DSP mods |
| Za'Dha Adamantking | Shared pools + RES_RANK |
| Pasuk | LoS warp + skill-choose (too modern) |
| Gotoh Zha / Tlugvi / card kings | Rage / spell-choose / immunities |
| Scripts already on open VMJ PRs | 414 paths grepped; not re-added |

## ID notes

No new pool/group/spawn IDs. No SQL row edits in this batch.
