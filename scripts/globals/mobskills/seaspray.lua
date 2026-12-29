---------------------------------------------
-- Seaspray
-- Family: Orobon
-- Description: Water breath damage in a fan. Additional Effect: Slow.
-- Source: LSB ee1f794 scripts/actions/mobskills/seaspray.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    -- LSB: 12.5% HP breath, cap 500, Slow power 3500 for 30-60s
    local dmgmod = MobBreathMove(mob, target, 0.125, 1, ELE_WATER, 500);
    local dmg = MobFinalAdjustments(dmgmod,mob,skill,target,MOBSKILL_BREATH,MOBPARAM_WATER,MOBPARAM_IGNORE_SHADOWS);

    MobStatusEffectMove(mob, target, EFFECT_SLOW, 3500, 0, math.random(30, 60));

    target:delHP(dmg);
    return dmg;
end;
