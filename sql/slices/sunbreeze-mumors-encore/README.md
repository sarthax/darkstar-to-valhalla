# Sunbreeze: Mumor's Encore (Qu'Bia Arena BCNM) - scaffolding

Branch `feature/sunbreeze-mumors-encore`. Research: `docs/sunbreeze-event/` (capture 473). Rebuild the map server (mob skill ids above 4095), install `install.sql`, then start it.

Flow: Domenic (Lower Jeuno) option 5 (already present, 1000 gil) -> Qu'Bia Burning Circle -> bcnm 534 -> Ullegore Corse (P1, dies) -> Elvaan (P2, at 66% HP P3: Mumor's Eternal Vana Illusion fails, Ullegore uses Eternal Vana Dullness) -> Mumor casts Shining Epilogue and falls (scripted) -> kill Elvaan = win -> 6x Ullegore Statue (bcnm_loot 181).

## Placeholders / unverified (do not treat as retail)
- bcnmId 534. Spawn positions, models: from capture 473 (Corse 0x0554, Elvaan 0x0DFA, Mumor 0x0C20 at offset 2 of the look blob; Corse (-400,-202.125,394.5), Elvaan (-399.989,-202.125,397.197), Mumor (-400,-202.125,415.5)). Still run `!checknav`; player entry positions not checked. Ullegore family 74 unverified.
- After-party Pass = key item 3153 (client-verified); required for entry and consumed on entry. Grant for testing: `!addkeyitem 3153` (or AFTER_PARTY_PASS).
- Item 3728 row created (did not exist), flagged Rare/Ex (49152): capture 473 shows 6 statues dropped, 1 player obtained, the rest "do not meet the requirements...lost" (Rare duplicates). bcnm_loot has 6 single-roll groups. Stack size still guessed.
- Phase-3 trigger 66% HP derived from capture timing; aura values, Gloom damage cap (1-2), Smash/Hand/Firesday damage are flat placeholders.
- Mob skill ids are retail (307 Substitute, 4108-4114); anim ids from capture 473; FourCC mapping still pending ProcMon trace.
- Win/lose csid args (0x7d01 ... 22) unverified; exit event 32001 not special-cased; Zeid/Trion post-win not built.
- Memento Mori/Silence Seal reuse rows 530/531; Envoutement (532) has no Lua script so it is left out of the list; Manafont not included.
- Mumor is an ally via `battlefield:insertAlly(18814)` (allegiance 1), once per battlefield; untested in game.
- Shining Epilogue delay (15s) is shorter than the capture (~67s) for testing.
