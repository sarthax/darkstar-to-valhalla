---------------------------------------------
-- Erosion Dust
-- Family: Wamoura
-- Description: Fire magical damage. Additional Effect: Dia with DEF Down (subpower 25).
-- Source: LSB ee1f794 scripts/actions/mobskills/erosion_dust.lua (adapted to DSP API)
-- Dia DEF Down must be set at addStatusEffect time (onEffectGain reads subPower once).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
require("scripts/globals/utils");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 1;
    local info = MobMagicalMove(mob,target,skill,(mob:getMainLvl()+2)*3.3,ELE_FIRE,dmgmod,TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg,mob,skill,target,MOBSKILL_MAGICAL,MOBPARAM_FIRE,MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);

    -- LSB: Dia power 11, tick 3, duration 30, subpower 25 (DEF Down)
    if (target:canGainStatusEffect(EFFECT_DIA, 11)) then
        local element = mob:getStatusEffectElement(EFFECT_DIA);
        local resist = applyPlayerResistance(mob, EFFECT_DIA, target, mob:getStat(MOD_INT)-target:getStat(MOD_INT), 0, element);
        if (resist >= 0.25) then
            local duration = utils.clamp(30 * resist, 1);
            target:addStatusEffect(EFFECT_DIA, 11, 3, duration, 0, 25);
        end
    end

    return dmg;
end;
