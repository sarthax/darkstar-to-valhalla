---------------------------------------------
--  Citadel Buster
--
--  Family: Ultima (Proto-Ultima only)
--  Description: Extreme Light damage in an AoE around the target. Additional effect: Enmity reset.
--  Type: Magical (Light)
--  Utsusemi/Blink absorb: Ignores shadows
--  Notes: LSB ee1f794 id 1540 (anim 1081, range 20, target sphere r8).
--         Fixed baseDamage 2088 * fTP 1; NM list 729 only (not shared Ultima 728).
---------------------------------------------
require("scripts/globals/settings");
require("scripts/globals/status");
require("scripts/globals/monstertpmoves");
---------------------------------------------

function onMobSkillCheck(target,mob,skill)
    return 0;
end;

function onMobWeaponSkill(target, mob, skill)
    local dmgmod = 1;
    local info = MobMagicalMove(mob, target, skill, 2088, ELE_LIGHT, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_LIGHT, MOBPARAM_IGNORE_SHADOWS);

    target:delHP(dmg);
    mob:resetEnmity(target);
    return dmg;
end;
