-----------------------------------
--
--     EFFECT_BOOST
--
--  Normal boost (power) = ATTP
--  Fantod / Yovra fluorescence: subPower == 1 and mob target => MAIN_DMG_RATING
--  (LSB ee1f794: power 400 quadruples weapon damage via (wdmg*power/100)-wdmg)
-----------------------------------

require("scripts/globals/status");

-----------------------------------
-- onEffectGain Action
-----------------------------------

function onEffectGain(target,effect)
    if (effect:getSubPower() == 1 and target:isMob()) then
        local baseDamage = target:getWeaponDmg();
        local power = math.max(0, math.floor((baseDamage * effect:getPower() / 100) - baseDamage));
        target:addMod(MOD_MAIN_DMG_RATING, power);
        effect:setPower(power); -- store applied rating so onEffectLose can remove it
    else
        target:addMod(MOD_ATTP,effect:getPower());
    end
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
    if (effect:getSubPower() == 1 and target:isMob()) then
        target:delMod(MOD_MAIN_DMG_RATING, effect:getPower());
    else
        target:delMod(MOD_ATTP,effect:getPower());
    end
end;
