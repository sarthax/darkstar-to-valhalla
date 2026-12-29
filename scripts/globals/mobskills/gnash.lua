---------------------------------------------
-- Gnash
-- Family: Orobon
-- Description: Chews on a single target, dealing ~45-55% of current HP and resetting enmity.
-- Source: LSB ee1f794 scripts/actions/mobskills/gnash.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local currentHP = target:getHP();
    local damage = currentHP * (math.random(45, 55) / 100);
    local dmg = MobFinalAdjustments(damage,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_PIERCE,MOBPARAM_IGNORE_SHADOWS);

    target:delHP(dmg);
    mob:resetEnmity(target);
    return dmg;
end;
