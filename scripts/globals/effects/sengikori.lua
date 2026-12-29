-----------------------------------
--
-- EFFECT_SENGIKORI
-- Bonus to skillchain and magic burst damage from next WS.
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_SKILLCHAINBONUS, effect:getPower());
    target:addMod(MOD_MAG_BURST_BONUS, effect:getPower());
end;

-----------------------------------
-- onEffectTick Action
-----------------------------------

function onEffectTick(target,effect)
end;

-----------------------------------
-- onEffectLose Action
-----------------------------------

function onEffectLose(target,effect)
    target:delMod(MOD_SKILLCHAINBONUS, effect:getPower());
    target:delMod(MOD_MAG_BURST_BONUS, effect:getPower());
end;
