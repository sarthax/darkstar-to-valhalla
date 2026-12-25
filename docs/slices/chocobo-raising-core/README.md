# chocobo-raising-core

> **Current state (2026-12-24):** slices 1-5 and mounts are in `main`; the crying handkerchief is in PR 106. See [ROADMAP.md](ROADMAP.md) for open items and [TEST_PLAN.md](TEST_PLAN.md) for evidence. The text below describes the original Phase 0 only.

Phase 0 of the Chocobo Raising port (LandSandBoat -> DSP). Branch `feature/chocobo-raising-core`. Audit: Toolkit PR 1149, issue 1129.

## Contents
- `CItem` exdata Lua accessors: `item:getExData()`, `item:setExData(t)`; `player:addItemExData(id, t[, silence])`, `player:saveItemExData(loc, slot)`.
- Schema: `char_chocobos` (new), `char_pet.chocobo_user_data` blob. Migration: `sql/slices/chocobo-raising-core/up.sql` / `down.sql`.
- `CCharEntity::m_chocoboUserData` (32 bytes) loaded in `LoadChar`.
- Bindings: getChocoboRaisingInfo, setChocoboRaisingInfo, deleteRaisedChocobo, getChocoboUserData, setChocoboUserData, registerChocobo, getFieldChocobo.
- Character delete removes the `char_chocobos` row (login/lobby.cpp).

## Not included in the original Phase 0 tag
Trainer scripts, mount packet/model, whistle, racing. `ChocoboCustomProperties` bit layout is unverified for this client.

## Historical Phase 0 status (superseded by later evidence)
Syntax-checked (VS2019 /Zs) only. Migration NOT applied to the live DB. No runtime evidence yet.
