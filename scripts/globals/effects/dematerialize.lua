-----------------------------------
--
--    EFFECT_DEMATERIALIZE
--    Full phys/magic/breath immunity.
--    Valhalla UDMG* is percent (/100); LSB uses base 10000 (-10000).
--
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    target:addMod(MOD_UDMGPHYS,-100);
    target:addMod(MOD_UDMGMAGIC,-100);
    target:addMod(MOD_UDMGBREATH,-100);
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
    target:delMod(MOD_UDMGPHYS,-100);
    target:delMod(MOD_UDMGMAGIC,-100);
    target:delMod(MOD_UDMGBREATH,-100);
end;
