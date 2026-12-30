-----------------------------------------
-- Nightmare (Diabolos)
-- AoE Sleep + Bio. Removes existing Dia/Bio before applying Bio
-- (LSB ee1f794 pet nightmare). Sleep I approximates avatar Nightmare sleep.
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
        -- LSB: strip Dia/Bio then apply Bio alongside Sleep
        target:delStatusEffectSilent(EFFECT_DIA);
        target:delStatusEffectSilent(EFFECT_BIO);
        target:addStatusEffect(EFFECT_BIO,2,3,duration,EFFECTFLAG_ERASABLE,10);
    end

    return EFFECT_SLEEP_I;
end;
