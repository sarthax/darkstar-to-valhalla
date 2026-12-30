---------------------------------------------
--  Antigravity
--
--  Family: Gears
--  Description: Deals Light damage to targets in range. Knockback from SQL.
--  Type: Magical (Light)
--  Notes: LSB ee1f794 id 2047 (antigravity_2); base (getMainLvl()+2)*fTP 2.0,
--         wipe shadows. Knockback 5 on skill row.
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
    local info = MobMagicalMove(mob, target, skill, (mob:getMainLvl() + 2) * 2, ELE_LIGHT, dmgmod, TP_NO_EFFECT);
    local dmg = MobFinalAdjustments(info.dmg, mob, skill, target, MOBSKILL_MAGICAL, MOBPARAM_LIGHT, MOBPARAM_WIPE_SHADOWS);
    target:delHP(dmg);
    return dmg;
end;
