# Sunbreeze: Mumor's Encore (Qu'Bia Arena BCNM) - scaffolding

Branch `feature/sunbreeze-mumors-encore`. Research: `docs/sunbreeze-event/` (capture 473). Install `install.sql`, then a full map-server restart.

Flow: Domenic (Lower Jeuno) option 5 (already present, 1000 gil) -> Qu'Bia Burning Circle -> bcnm 534 -> Ullegore Corse (P1, dies) -> Elvaan (P2, at 66% HP P3 opener Eternal Vana Dullness) -> Mumor casts Shining Epilogue and dies (scripted) -> kill Elvaan = win -> 6x Ullegore Statue (bcnm_loot 181).

## Placeholders / unverified (do not treat as retail)
- bcnmId 534; battlefield area/mob positions (copied from bcnm 512 area 1, run `!checknav`).
- Corse-form model (uses Elvaan 0x089B); Ullegore family 74.
- After-party Pass: no DSP key item. Entry gate = char var `EncorePass==1` (GM-set) or `AFTER_PARTY_PASS` if ever defined. Pass is NOT consumed on entry yet.
- Item 3728 row created (did not exist); flags/stack guessed. Statue drop-restriction ("do not meet the requirements") not implemented.
- Phase-3 trigger 66% HP derived from capture timing; aura values, Gloom damage cap (1-2), Smash/Hand/Firesday damage are flat placeholders.
- Mob skill ids 3868-3874 are new; anim ids from capture 473; FourCC mapping still pending ProcMon trace.
- Win/lose csid args (0x7d01 ... 22) unverified; exit event 32001 not special-cased; Zeid/Trion post-win not built.
- Memento Mori/Silence Seal reuse rows 530/531; Envoutement (532) has no Lua script so it is left out of the list; Manafont not included.
- Mumor is an ally via `battlefield:insertAlly(18814)` (allegiance 1); untested that insertAlly works for a non-Trion pool.
