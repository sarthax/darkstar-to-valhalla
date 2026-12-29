-----------------------------------
--
-- EFFECT_MANA_WALL
-- DSP Mod::DMG is percent; -50 ~= 50% damage taken reduction (LSB uses -5000 in 0.1% scale).
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_DMG, -50);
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
    target:delMod(MOD_DMG, -50);
end;
