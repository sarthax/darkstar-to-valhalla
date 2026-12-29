---------------------------------------------
-- Feral Peck
-- Family: Amphiptere
-- Description: Deals ~90% of target's current HP as piercing damage.
-- Source: LSB ee1f794 scripts/actions/mobskills/feral_peck.lua (adapted to DSP API)
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local damage = target:getHP() * 0.90;
    local dmg = MobFinalAdjustments(damage,mob,skill,target,MOBSKILL_PHYSICAL,MOBPARAM_PIERCE,MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
