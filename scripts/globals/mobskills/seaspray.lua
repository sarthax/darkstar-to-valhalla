---------------------------------------------
-- Seaspray
-- Family: Orobon
-- Description: Water breath damage in a fan. Additional Effect: Slow.
-- Source: LSB ee1f794 scripts/actions/mobskills/seaspray.lua (adapted to DSP API)
-- Slow: LSB 3500/10000 (=35%) -> DSP 1024-scale floor(3500*1024/10000)=358
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = MobBreathMove(mob, target, 0.125, 1, ELE_WATER, 500);
    local dmg = MobFinalAdjustments(dmgmod,mob,skill,target,MOBSKILL_BREATH,MOBPARAM_WATER,MOBPARAM_IGNORE_SHADOWS);

    MobStatusEffectMove(mob, target, EFFECT_SLOW, 358, 0, math.random(30, 60));

    target:delHP(dmg);
    return dmg;
end;
