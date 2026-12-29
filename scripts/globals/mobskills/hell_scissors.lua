---------------------------------------------
--  Hell Scissors
--
--  Description: Damage equal to 95% of target's HP. Resets enmity.
--  Type: Physical (Slashing)
--  Notes: LSB ee1f794; ignores shadows.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmg = MobFinalAdjustments(target:getHP() * 0.95, mob, skill, target, MOBSKILL_PHYSICAL, MOBPARAM_SLASH, MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    mob:resetEnmity(target);
    return dmg;
end;
