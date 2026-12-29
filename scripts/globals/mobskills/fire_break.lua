---------------------------------------------
--  Fire Break
--
--  Family: Wamoura
--  Description: Fire breath to enemies in a fan-shaped area.
--  Type: Breath (Fire)
--  Notes: LSB ee1f794; ~12.3% HP breath, cap 700.
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------
function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = MobBreathMove(mob, target, 0.123, 1, ELE_FIRE, 700);
    local dmg = MobFinalAdjustments(dmgmod, mob, skill, target, MOBSKILL_BREATH, MOBPARAM_FIRE, MOBPARAM_IGNORE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
