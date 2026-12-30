# nm-scripts-14 skips

## Per-script omissions (LSB features not ported)

| Mob | Skipped | Why |
|-----|---------|-----|
| Peerifool | Silent STUN hold on spawn | LSB effect table form unsupported |
| Derakbak / Chaa Paqa | `xi.pet.setMobPet` | No DSP equivalent used in prior batches |
| Eldhrimnir / Hyakume / Picolaton | `addImmunity` Lua | DB-only / skip rule |
| Eldhrimnir | `SILENCE_RES_RANK` | Skip RES_RANK |
| Hyakume | `onMobMobskillChoose`, hunts/magian | Unsupported / skip hunts |
| Brazen Bones / Picolaton / Hyakume | `xi.hunts` | Skip hunts |
| Velionis | rage mixin; casting-gate on spikes | Rage mixin absent; simplified spikes |
| Vulpangue | rage mixin; day-element FIRE_ABSORB | Rage mixin absent; day API fragile |
| Gotoh Zha | entire script | Needs rage + AnimationSub job switch + spell lists |
| Splacknuck | entire script | Spawn row is group 0 at (0,0,0) — not a real spawn |
| Princess Jelly / Tlugvi / card kings | entire scripts | Heavy modern APIs (spell-choose, immunities, masks) |
| Riverne Gobmuffin trio | entire scripts | Zone ID SUPERLINK + behavior listeners |

## Restack note

Water_Leaper / Eldhrimnir already exist on `feat/quests-ws-1` / upstream #232+#233+#255+#296 as Annals stubs. This batch **modifies** those files (LSB combat + `wsQuest.onAnnalsNmDeath`) instead of adding duplicates.

## ID collision notes

- No new pool/group/spawn IDs allocated.
- cmbDmgMult only on exclusive pools grepped free of other spawn names.
