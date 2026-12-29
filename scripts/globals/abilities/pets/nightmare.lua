-----------------------------------------
-- Nightmare (Diabolos)
-- AoE Sleep (DoT does not break this sleep the way normal sleep does on retail;
-- DSP approximates with Sleep I).
-----------------------------------------

require("scripts/globals/monstertpmoves");
require("scripts/globals/status");
require("scripts/globals/magic");
require("scripts/globals/msg");

-----------------------------------------
-- onAbilityCheck
-----------------------------------------

function onAbilityCheck(player, target, ability)
    return 0,0;
end;

-----------------------------------------
-- onPetAbility
-----------------------------------------

function onPetAbility(target, pet, skill)
    local duration = 90;
    local resm = applyPlayerResistance(pet,-1,target,pet:getStat(MOD_INT)-target:getStat(MOD_INT),ELEMENTAL_MAGIC_SKILL, 5);
    if (resm < 0.5) then
        skill:setMsg(msgBasic.RESIST);
        return EFFECT_SLEEP_I;
    end
    duration = duration * resm;
    if (target:hasImmunity(1) or hasSleepEffects(target)) then
        skill:setMsg(msgBasic.NO_EFFECT);
    else
        skill:setMsg(msgBasic.ENFEEB);
        target:addStatusEffect(EFFECT_SLEEP_I,1,0,duration);
    end

    return EFFECT_SLEEP_I;
end;
