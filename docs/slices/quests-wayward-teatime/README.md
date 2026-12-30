# quests-wayward-teatime

Ports two missing ≤Lv90 ToAU PUP AF side quests from LSB `ee1f794`. Base: fork **#249** / `cursor/nm-scripts-17-489e` (upstream **#329**). Port-only; existing No Strings Attached Iruki flow unchanged (CSIDs `0x0103`–`0x010b`).

## Quests

| Quest | Log | Key NPCs / sites |
| --- | --- | --- |
| The Wayward Automaton | Aht Urhgan 27 | Iruki-Waraki; Dnegan (Nashmau); Caedarva `qm9` + Caedarva Toad |
| Operation Teatime | Aht Urhgan 28 | Iruki-Waraki (trade Chai + Sleeping Potion); Dnegan day-gate; Caedarva `qm10` |

## Not in this PR

| Quest | Reason |
| --- | --- |
| Puppetmaster Blues (AU 29) | LSB has Quest:new; needs Talacca Cove BCNM / `qm8` / Shamarhaan wiring not present on Valhalla main yet |
| Mamook AU gaps (Two Horn, Moment of Truth, Prince and Hopper, Get the Picture, Give Peace) | Mamook lane skipped |
| Her Memories / WotG nation / Colossus | Mission-helper or post-Eternal Mercenary deps; other open stacks |

## Open-PR check (no duplicate)

Covered elsewhere: toau-1 / #118+#234, #136+#358 four-quest, serpent #189+#359, Dawn #277+#344, Omens/Transformations/Striking/Prankster/Die/Embers/Soothing/Lost Book stacks, WS #6/#15, Balasiel #194+#360. None own Wayward / Teatime.

**Restacked on #249:** `Caedarva_Toad.lua` keeps #249’s NM stub (REGAIN spawn) and adds Wayward `onMobDeath` (`TheWaywardAutomatonNM`).

## ID sources

- Events / flow → LSB `ee1f794` `Iruki-Waraki.lua`, `Dnegan.lua`, `Caedarva_Mire/npcs/qm9.lua`, `qm10.lua`, `mobs/Caedarva_Toad.lua`
- NPC ids / coords / names → `sql/npc_list.sql` (`17101325` qm9, `17101326` qm10)
- Mob id → `scripts/zones/Caedarva_Mire/IDs.lua` `CAEDARVA_TOAD` = `17101145` / `sql/mob_spawn_points.sql`
- TextIDs 7600/7601 → LSB `Caedarva_Mire/IDs.lua`
- Items 17858 Turbo Animator, 15602 Puppetry Churidars, 4161 Sleeping Potion, 5570 Cup of Chai → LSB item enum / existing sql
- Day-gate → `VanadielDayOfTheYear()` (Valhalla idiom; LSB `VanadielUniqueDay` has no binding — same note as Lance Corporal helpers)

## SQL import steps

n/a (npc_list / mob_spawn already present)

## Local test checklist

- [ ] Whitegate Iruki: PUP ≥40, No Strings complete → CS 774 starts Wayward; Prog=1
- [ ] Nashmau Dnegan on Wayward Prog 1 → CS 289 → Prog=2
- [ ] Caedarva qm9 (I-10 island) Prog 2 → HIDEOUS_BEAST_EMERGES + spawn Toad 17101145; on death set NM flag; re-trigger → CS 14 → Prog=3
- [ ] Iruki Prog 3 → CS 776 → complete + Turbo Animator 17858
- [ ] Iruki PUP ≥50 after Wayward → CS 778 starts Teatime; trade Chai+Sleeping Potion → CS 780 Prog=2
- [ ] Dnegan Teatime Prog 2, different Vana'diel day → CS 290 option 1 → Prog=3
- [ ] Caedarva qm10 (K-5) Prog 3 → CS 15 → complete + Puppetry Churidars 15602
- [ ] Iruki No Strings incomplete paths still use 0x0104/0x0105/0x010a/0x0103 only

## Could not verify

- Live CS dialog / option indices on 289/290/14/15
- Toad combat feel (LSB BASE_DAMAGE_MULTIPLIER / RES_RANK mods omitted — no DSP binding)
- Exact Teatime invite option that advances vs day-gates (LSB option 0 vs 1)
