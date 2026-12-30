# chocobo-raising-core

> **Current integration status (2026-12-11):** The retained branch head `be9e866` is integrated in main `f1b568a`. The original v1 tag is Phase 0 only. Later trainer, care, breeding, whistle and competing work and the separate Chocobo Mounts branch are integrated; historical runtime tests are recorded in [TEST_PLAN.md](TEST_PLAN.md) and [ROADMAP.md](ROADMAP.md). Full regression, real-client rendering and racing are not qualified. The original Phase 0 scope below is retained as historical context.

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
